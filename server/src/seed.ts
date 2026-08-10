import "dotenv/config"
import { prisma } from "./lib/db"
import { logger } from "./lib/logger"

interface SeedEpisode {
	title: string
	description: string
	isFree: boolean
}

interface SeedMovie {
	slug: string
	title: string
	tagline: string
	description: string
	genre: string
	year: number
	rating: number
	price: number
	featured: boolean
	episodes: SeedEpisode[]
}

const MOVIES: SeedMovie[] = [
	{
		slug: "neon-midnight",
		title: "Neon Midnight",
		tagline: "Some crimes never leave the city.",
		description:
			"A getaway driver takes one last job through the rain-slicked streets of a city that never sleeps, where every light hides a shadow and every turn is a trap.",
		genre: "Crime",
		year: 2025,
		rating: 4.6,
		price: 499,
		featured: true,
		episodes: [
			{
				title: "Ignition",
				description: "The call comes at 2 a.m. The engine is already running.",
				isFree: true,
			},
			{
				title: "Echoes",
				description: "Headlights catch what should have stayed in the dark.",
				isFree: false,
			},
			{
				title: "Final Cut",
				description: "The deal goes sideways and the streets close in.",
				isFree: false,
			},
			{
				title: "Afterglow",
				description: "Daybreak never forgives. Neither does the city.",
				isFree: false,
			},
		],
	},
	{
		slug: "the-last-broadcast",
		title: "The Last Broadcast",
		tagline: "The signal ended. The story did not.",
		description:
			"A late-night radio host receives a transmission from a frequency that stopped broadcasting decades ago. The voice on the other end knows her name.",
		genre: "Sci-Fi",
		year: 2024,
		rating: 4.4,
		price: 599,
		featured: true,
		episodes: [
			{
				title: "First Contact",
				description: "Static turns into a voice that should be dead.",
				isFree: true,
			},
			{
				title: "Static",
				description: "Every pause in the signal carries a warning.",
				isFree: false,
			},
			{
				title: "Transmission",
				description: "The broadcast tells her where to go next.",
				isFree: false,
			},
			{
				title: "Epilogue",
				description: "The final transmission was never meant for her.",
				isFree: false,
			},
		],
	},
	{
		slug: "crimson-lullaby",
		title: "Crimson Lullaby",
		tagline: "Sleep is where it finds you.",
		description:
			"A grieving mother discovers her child's nursery rhyme hides a doorway. Each night the lullaby gets closer until she learns what it is really singing to.",
		genre: "Horror",
		year: 2023,
		rating: 4.1,
		price: 499,
		featured: false,
		episodes: [
			{
				title: "The Visit",
				description: "It knocks three times. Always three times.",
				isFree: true,
			},
			{
				title: "The Awakening",
				description: "The rhyme changes every time she says it.",
				isFree: false,
			},
			{
				title: "The Silence",
				description: "The house goes quiet right before it comes.",
				isFree: false,
			},
			{
				title: "Dawn",
				description: "Morning comes. It never really leaves.",
				isFree: false,
			},
		],
	},
	{
		slug: "golden-hour-heist",
		title: "Golden Hour Heist",
		tagline: "Perfect timing. Wrong crew.",
		description:
			"Six minutes, one vault, and the sun dropping behind the skyline. A crew of misfits races the sunset to pull off the most beautiful robbery the city has ever seen.",
		genre: "Action",
		year: 2025,
		rating: 4.7,
		price: 549,
		featured: true,
		episodes: [
			{
				title: "Setup",
				description: "The plan is beautiful on paper.",
				isFree: true,
			},
			{
				title: "The Job",
				description: "Everything that can go wrong starts going wrong.",
				isFree: false,
			},
			{
				title: "The Getaway",
				description: "The sun is down and the road is closing.",
				isFree: false,
			},
			{
				title: "Payday",
				description: "The split is the hardest part of the score.",
				isFree: false,
			},
		],
	},
	{
		slug: "static-dreams",
		title: "Static Dreams",
		tagline: "Every channel is a memory.",
		description:
			"In a near future, dreams are broadcast on a dead channel. A night-shift archivist starts recognizing faces from a life she never lived and a past that hasn't happened yet.",
		genre: "Drama",
		year: 2024,
		rating: 4.3,
		price: 449,
		featured: false,
		episodes: [
			{
				title: "Tuning In",
				description: "Channel 404 only ever shows static.",
				isFree: true,
			},
			{
				title: "The Feed",
				description: "The static starts showing pictures.",
				isFree: false,
			},
			{
				title: "Ghost Frequencies",
				description: "She finds a face she knows too well.",
				isFree: false,
			},
			{
				title: "Broadcast",
				description: "Someone is watching the same dream back.",
				isFree: false,
			},
		],
	},
	{
		slug: "violet-rain",
		title: "Violet Rain",
		tagline: "It always rains after midnight.",
		description:
			"Two strangers share the same umbrella during the city's impossible violet rainstorm. What starts as one accidental evening unravels across a lifetime of what-ifs.",
		genre: "Romance",
		year: 2023,
		rating: 4.5,
		price: 399,
		featured: false,
		episodes: [
			{
				title: "Downpour",
				description: "The storm starts the way they meet.",
				isFree: true,
			},
			{
				title: "Umbrellas",
				description: "One umbrella is never enough.",
				isFree: false,
			},
			{
				title: "Afterglow",
				description: "The rain stops. The wanting doesn't.",
				isFree: false,
			},
			{
				title: "Sunrise",
				description: "Some storms end. Some just begin again.",
				isFree: false,
			},
		],
	},
]

async function main() {
	logger.info("Seeding movies…")

	for (const movie of MOVIES) {
		const totalDuration = movie.episodes.length * 14

		const { slug, episodes, ...movieData } = movie

		const saved = await prisma.movie.upsert({
			where: { id: slug },
			create: {
				...movieData,
				id: slug,
				duration: totalDuration,
				posterUrl: `/media/${slug}/poster.jpg`,
				backdropUrl: `/media/${slug}/backdrop.jpg`,
			},
			update: {
				...movieData,
				duration: totalDuration,
				posterUrl: `/media/${slug}/poster.jpg`,
				backdropUrl: `/media/${slug}/backdrop.jpg`,
			},
		})

		for (let i = 0; i < episodes.length; i++) {
			const ep = episodes[i]!
			await prisma.episode.upsert({
				where: { movieId_number: { movieId: saved.id, number: i + 1 } },
				create: {
					movieId: saved.id,
					number: i + 1,
					title: ep.title,
					description: ep.description,
					duration: 14,
					isFree: ep.isFree,
					hlsUrl: `/media/${slug}/episodes/episode-${i + 1}/master.m3u8`,
					thumbnailUrl: `/media/${slug}/backdrop.jpg`,
				},
				update: {
					title: ep.title,
					description: ep.description,
					duration: 14,
					isFree: ep.isFree,
					hlsUrl: `/media/${slug}/episodes/episode-${i + 1}/master.m3u8`,
					thumbnailUrl: `/media/${slug}/backdrop.jpg`,
				},
			})
		}

		logger.info(`  ✓ ${movie.title} (${episodes.length} episodes)`)
	}

	const counts = {
		movies: await prisma.movie.count(),
		episodes: await prisma.episode.count(),
		purchases: await prisma.purchase.count(),
	}
	logger.info(`Seed complete: ${JSON.stringify(counts)}`)
}

main()
	.then(() => prisma.$disconnect())
	.catch(async (error) => {
		logger.error(error, "Seed failed")
		await prisma.$disconnect()
		process.exit(1)
	})
