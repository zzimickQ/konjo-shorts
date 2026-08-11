import "dotenv/config"
import type { SpawnOptions } from "node:child_process"
import { spawn } from "node:child_process"
import { mkdir, readdir, rm, stat } from "node:fs/promises"
import path from "node:path"
import { prisma } from "./lib/db"
import { logger } from "./lib/logger"

const SERVER_ROOT = path.resolve(import.meta.dirname, "..")
const MEDIA_DIR = path.join(SERVER_ROOT, "media")
const SOURCES_DIR = path.join(MEDIA_DIR, "sources")
const HLS_DIR = path.join(MEDIA_DIR, "hls")

const VIDEO_EXTENSIONS = new Set([
	"mp4",
	"mov",
	"mkv",
	"webm",
	"avi",
	"m4v",
	"mpg",
	"mpeg",
	"ts",
	"m2ts",
	"flv",
	"wmv",
	"3gp",
])

const args = process.argv.slice(2)
const reset = args.includes("--reset")
const dryRun = args.includes("--dry-run")

interface ProbeInfo {
	duration: number
	height: number
	hasAudio: boolean
}

interface Source extends ProbeInfo {
	file: string
	slug: string
}

interface EpisodeRef {
	id: string
	movieId: string
	number: number
}

// --- helpers ---------------------------------------------------------------

function run(cmd: string, cmdArgs: string[], cwd?: string): Promise<string> {
	return new Promise((resolve, reject) => {
		const opts: SpawnOptions = { stdio: ["ignore", "pipe", "pipe"] }
		if (cwd) opts.cwd = cwd
		const proc = spawn(cmd, cmdArgs, opts)
		let out = ""
		let err = ""
		proc.stdout?.on("data", (d) => (out += d.toString()))
		proc.stderr?.on("data", (d) => (err += d.toString()))
		proc.on("error", (e) =>
			reject(new Error(`${cmd} could not be started: ${e.message}`)),
		)
		proc.on("close", (code) => {
			if (code === 0) resolve(err + out)
			else reject(new Error(`${cmd} exited with code ${code}: ${err.trim()}`))
		})
	})
}

// ffmpeg exits 1 when given an input with no output, so probe parses stderr
// directly instead of relying on the exit code.
function probe(file: string): Promise<ProbeInfo> {
	return new Promise((resolve, reject) => {
		const proc = spawn(
			"ffmpeg",
			["-hide_banner", "-i", file],
			{ stdio: ["ignore", "pipe", "pipe"] },
		)
		let out = ""
		let err = ""
		proc.stdout.on("data", (d) => (out += d.toString()))
		proc.stderr.on("data", (d) => (err += d.toString()))
		proc.on("error", (e) =>
			reject(new Error(`ffmpeg could not be started: ${e.message}`)),
		)
		proc.on("close", () => {
			const info = `${err}\n${out}`
			const durationMatch = info.match(/Duration:\s*(\d+):(\d+):(\d+\.?\d*)/)
			const duration = durationMatch
				? Number(durationMatch[1]) * 3600 +
					Number(durationMatch[2]) * 60 +
					Number(durationMatch[3])
				: 0
			const videoMatch = info.match(/Stream.*Video:.*\b\d{2,5}x(\d{2,5})\b/)
			const height = videoMatch ? Number(videoMatch[1]) : 0
			const hasAudio = /Stream.*Audio:/.test(info)
			resolve({ duration, height, hasAudio })
		})
	})
}

function slugify(input: string): string {
	return input
		.toLowerCase()
		.replace(/[^a-z0-9]+/g, "-")
		.replace(/^-+|-+$/g, "")
}

function uniqueSlugs(stems: string[]): string[] {
	const used = new Map<string, number>()
	return stems.map((stem) => {
		const base = slugify(stem)
		const count = used.get(base) ?? 0
		used.set(base, count + 1)
		return count === 0 ? base : `${base}-${count + 1}`
	})
}

function shuffle<T>(arr: readonly T[]): T[] {
	const a = [...arr]
	for (let i = a.length - 1; i > 0; i--) {
		const j = Math.floor(Math.random() * (i + 1))
		;[a[i], a[j]] = [a[j]!, a[i]!]
	}
	return a
}

function formatDuration(seconds: number): string {
	const total = Math.round(seconds)
	const m = Math.floor(total / 60)
	const s = total % 60
	return `${m}:${String(s).padStart(2, "0")}`
}

// --- ffmpeg pipelines -------------------------------------------------------

async function generateHls(source: Source): Promise<void> {
	const outDir = path.join(HLS_DIR, source.slug)
	await mkdir(outDir, { recursive: true })

	const cmdArgs = [
		"-hide_banner",
		"-loglevel",
		"error",
		"-y",
		"-i",
		source.file,
		"-filter_complex",
		"[0:v]scale=-2:min(ih\\,720),format=yuv420p[v0];[0:v]scale=-2:min(ih\\,480),format=yuv420p[v1]",
	]
	if (source.hasAudio) {
		cmdArgs.push(
			"-map",
			"[v0]",
			"-map",
			"0:a:0",
			"-map",
			"[v1]",
			"-map",
			"0:a:0",
		)
	} else {
		cmdArgs.push("-map", "[v0]", "-map", "[v1]")
	}
	cmdArgs.push(
		"-c:v",
		"libx264",
		"-profile:v",
		"main",
		"-crf",
		"23",
		"-preset",
		"veryfast",
		"-g",
		"48",
		"-sc_threshold",
		"0",
	)
	if (source.hasAudio) {
		cmdArgs.push("-c:a", "aac", "-b:a", "128k", "-ac", "2")
	}
	const streamMap = source.hasAudio
		? "v:0,a:0,name:720p v:1,a:1,name:480p"
		: "v:0,name:720p v:1,name:480p"
	cmdArgs.push(
		"-var_stream_map",
		streamMap,
		"-f",
		"hls",
		"-hls_time",
		"6",
		"-hls_playlist_type",
		"vod",
		"-hls_segment_filename",
		"%v-%04d.ts",
		"-master_pl_name",
		"master.m3u8",
		"variant-%v.m3u8",
	)

	await run("ffmpeg", cmdArgs, outDir)
}

// Extract a still at `pct`% of the video duration (default 2%).
async function generateImage(
	file: string,
	out: string,
	duration: number,
	pct = 2,
): Promise<void> {
	await mkdir(path.dirname(out), { recursive: true })
	const t = Math.max((duration * pct) / 100, 0.001)
	await run("ffmpeg", [
		"-hide_banner",
		"-loglevel",
		"error",
		"-y",
		"-ss",
		t.toFixed(3),
		"-i",
		file,
		"-frames:v",
		"1",
		"-q:v",
		"3",
		out,
	])
}

async function generateThumbnail(source: Source): Promise<void> {
	const out = path.join(HLS_DIR, source.slug, "thumbnail.jpg")
	await generateImage(source.file, out, source.duration, 2)
}

async function generatePosterArt(source: Source, movieId: string): Promise<void> {
	const poster = path.join(MEDIA_DIR, movieId, "poster.jpg")
	const backdrop = path.join(MEDIA_DIR, movieId, "backdrop.jpg")
	await generateImage(
		source.file,
		poster,
		source.duration,
		2,
	)
	await run("ffmpeg", [
		"-hide_banner",
		"-loglevel",
		"error",
		"-y",
		"-ss",
		Math.max((source.duration * 2) / 100, 0.001).toFixed(3),
		"-i",
		source.file,
		"-vf",
		"scale=600:900:force_original_aspect_ratio=increase,crop=600:900",
		"-frames:v",
		"1",
		"-q:v",
		"3",
		poster,
	])
	await run("ffmpeg", [
		"-hide_banner",
		"-loglevel",
		"error",
		"-y",
		"-ss",
		Math.max((source.duration * 2) / 100, 0.001).toFixed(3),
		"-i",
		source.file,
		"-vf",
		"scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720",
		"-frames:v",
		"1",
		"-q:v",
		"3",
		backdrop,
	])
}

// --- main -------------------------------------------------------------------

async function main() {
	await run("ffmpeg", ["-version"])

	let entries: string[]
	try {
		entries = await readdir(SOURCES_DIR)
	} catch {
		logger.error(`Sources directory not found: ${SOURCES_DIR}`)
		logger.info("Place source videos (mp4/mov/mkv/webm/…) in media/sources first.")
		process.exit(1)
	}

	const files: string[] = []
	for (const entry of entries) {
		if (!VIDEO_EXTENSIONS.has(path.extname(entry).slice(1).toLowerCase())) {
			continue
		}
		const full = path.join(SOURCES_DIR, entry)
		if ((await stat(full)).isFile()) files.push(full)
	}
	if (files.length === 0) {
		logger.error(`No source videos found in ${SOURCES_DIR}`)
		logger.info("Place source videos (mp4/mov/mkv/webm/…) in media/sources first.")
		process.exit(1)
	}

	const probed: Source[] = []
	for (const file of files) {
		const info = await probe(file)
		const source: Source = { file, slug: "", ...info }
		probed.push(source)
		logger.info(
			`  probed ${path.basename(file)} — ${formatDuration(info.duration)}${
				info.height ? `, ${info.height}p` : ""
			}${info.hasAudio ? ", audio" : ", silent"}`,
		)
	}

	const slugs = uniqueSlugs(probed.map((p) => path.basename(p.file)))
	probed.forEach((p, i) => (p.slug = slugs[i]!))

	const movies = await prisma.movie.findMany({ select: { id: true } })
	const episodes = await prisma.episode.findMany({
		orderBy: [{ movieId: "asc" }, { number: "asc" }],
		select: { id: true, movieId: true, number: true },
	})
	if (episodes.length === 0) {
		logger.error("No episodes in the database. Run `pnpm seed` first.")
		process.exit(1)
	}

	// Randomly distribute sources to episodes. When there are more episodes than
	// sources, sources are reused round-robin.
	const shuffledEpisodes = shuffle(episodes)
	const shuffledSources = shuffle(probed)
	const assignment = new Map<string, Source>()
	shuffledEpisodes.forEach((ep, i) => {
		assignment.set(ep.id, shuffledSources[i % shuffledSources.length]!)
	})

	if (dryRun) {
		logger.info(
			{ sources: probed.length, episodes: episodes.length },
			"Dry run — assignments:",
		)
		for (const ep of episodes) {
			const src = assignment.get(ep.id)!
			logger.info(`  ${ep.movieId} #${ep.number} → ${src.slug} (${path.basename(src.file)})`)
		}
		return
	}

	if (reset) {
		logger.info("Resetting media/hls …")
		await rm(HLS_DIR, { recursive: true, force: true })
	}

	const generated = new Set<string>()
	for (const source of probed) {
		if (generated.has(source.slug)) continue
		logger.info(
			`  generating HLS + thumbnail for ${path.basename(source.file)} → media/hls/${source.slug}/`,
		)
		await generateHls(source)
		await generateThumbnail(source)
		generated.add(source.slug)
	}

	// Poster art per movie from the frame of the source assigned to its first episode.
	const posterDone = new Set<string>()
	const movieDurations = new Map<string, number>()
	for (const ep of episodes) {
		const src = assignment.get(ep.id)!
		movieDurations.set(
			ep.movieId,
			(movieDurations.get(ep.movieId) ?? 0) + Math.round(src.duration),
		)
		if (posterDone.has(ep.movieId)) continue
		posterDone.add(ep.movieId)
		logger.info(`  poster/backdrop for ${ep.movieId}`)
		await generatePosterArt(src, ep.movieId)
	}

	const episodeUpdates = episodes.map((ep) => {
		const src = assignment.get(ep.id)!
		return prisma.episode.update({
			where: { id: ep.id },
			data: {
				hlsUrl: `/media/hls/${src.slug}/master.m3u8`,
				thumbnailUrl: `/media/hls/${src.slug}/thumbnail.jpg`,
				duration: Math.round(src.duration),
			},
		})
	})
	await prisma.$transaction(episodeUpdates)

	const movieUpdates = movies.map((movie) =>
		prisma.movie.update({
			where: { id: movie.id },
			data: {
				duration: movieDurations.get(movie.id) ?? 0,
				posterUrl: `/media/${movie.id}/poster.jpg`,
				backdropUrl: `/media/${movie.id}/backdrop.jpg`,
			},
		}),
	)
	await prisma.$transaction(movieUpdates)

	logger.info(
		`Done. ${probed.length} sources → ${episodes.length} episodes. Media written to ${MEDIA_DIR}`,
	)
}

main()
	.then(() => prisma.$disconnect())
	.catch(async (error) => {
		logger.error(error, "Media generation failed")
		await prisma.$disconnect()
		process.exit(1)
	})
