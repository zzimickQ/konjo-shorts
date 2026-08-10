import { Router } from "express"
import type { IncomingHttpHeaders } from "node:http"
import { auth } from "../lib/auth"
import { prisma } from "../lib/db"

const movies = Router()

interface MovieListItem {
	id: string
	title: string
	tagline: string | null
	description: string
	genre: string
	year: number
	rating: number
	duration: number
	price: number
	posterUrl: string
	backdropUrl: string | null
	featured: boolean
	episodeCount: number
	purchased: boolean
}

function serializeMovie(movie: MovieRow, purchased: boolean): MovieListItem {
	return {
		id: movie.id,
		title: movie.title,
		tagline: movie.tagline,
		description: movie.description,
		genre: movie.genre,
		year: movie.year,
		rating: movie.rating,
		duration: movie.duration,
		price: movie.price,
		posterUrl: movie.posterUrl,
		backdropUrl: movie.backdropUrl,
		featured: movie.featured,
		episodeCount: movie._count?.episodes ?? movie.episodes?.length ?? 0,
		purchased,
	}
}

type MovieRow = Awaited<ReturnType<typeof prisma.movie.findUniqueOrThrow>> & {
	_count?: { episodes: number }
	episodes?: Array<{ id: string }>
}

async function purchasedMovieIds(headers: IncomingHttpHeaders): Promise<Set<string>> {
	const session = await auth.api.getSession({ headers })
	if (!session?.user) return new Set()
	const rows = await prisma.purchase.findMany({
		where: { userId: session.user.id },
		select: { movieId: true },
	})
	return new Set(rows.map((r) => r.movieId))
}

// GET /api/movies — catalog of short movies with poster art + titles.
movies.get("/", async (_req, res) => {
	const purchased = await purchasedMovieIds(_req.headers)
	const rows = await prisma.movie.findMany({
		include: { _count: { select: { episodes: true } } },
		orderBy: [{ featured: "desc" }, { title: "asc" }],
	})
	res.json(rows.map((row) => serializeMovie(row, purchased.has(row.id))))
})

// GET /api/movies/:id — full detail with episodes and per-episode access.
movies.get("/:id", async (req, res) => {
	const { id } = req.params
	const purchased = await purchasedMovieIds(req.headers)
	const row = await prisma.movie.findUnique({
		where: { id },
		include: {
			episodes: { orderBy: { number: "asc" } },
			_count: { select: { episodes: true } },
		},
	})
	if (!row) {
		return res.status(404).json({ error: "Movie not found" })
	}
	const isPurchased = purchased.has(row.id)
	res.json({
		...serializeMovie(row, isPurchased),
		episodes: row.episodes.map((ep) => ({
			id: ep.id,
			number: ep.number,
			title: ep.title,
			description: ep.description,
			duration: ep.duration,
			isFree: ep.isFree,
			unlocked: ep.isFree || isPurchased,
			hlsUrl: ep.hlsUrl,
			thumbnailUrl: ep.thumbnailUrl,
		})),
	})
})

// POST /api/movies/:id/purchase — unlock the full series (mock checkout).
movies.post("/:id/purchase", async (req, res) => {
	const session = await auth.api.getSession({ headers: req.headers })
	if (!session?.user) {
		return res.status(401).json({ error: "Authentication required" })
	}
	const { id } = req.params
	const movie = await prisma.movie.findUnique({ where: { id } })
	if (!movie) {
		return res.status(404).json({ error: "Movie not found" })
	}
	const existing = await prisma.purchase.findUnique({
		where: { userId_movieId: { userId: session.user.id, movieId: id } },
	})
	if (!existing) {
		await prisma.purchase.create({
			data: { userId: session.user.id, movieId: id, amount: movie.price },
		})
	}
	res.json({ purchased: true })
})

export default movies
