import { toNodeHandler } from "better-auth/node"
import cors from "cors"
import "dotenv/config"
import express from "express"
import { pinoHttp } from "pino-http"
import path from "node:path"
import { auth } from "./lib/auth"
import { logger } from "./lib/logger"
import movies from "./routes/movies"

const port = process.env.PORT || 3000

async function main() {
	const app = express()

	app.use(
		pinoHttp({
			logger,
			autoLogging: {
				ignore: (req) => req.url === "/api/auth/ok",
			},
			customLogLevel: (req, res, err) => {
				if (err || res.statusCode >= 500) return "error"
				if (res.statusCode >= 400) return "warn"
				return "info"
			},
			quietReqLogger: true,
			quietResLogger: true,
			customSuccessObject: (req, res, responseTime) => ({}),
			customSuccessMessage: (req, res, responseTime) =>
				`${req.method} [${res.statusCode}] ${req.originalUrl ?? req.url} ${responseTime}ms`,
		}),
	)
	app.use(
		cors({
			origin: process.env.TRUSTED_ORIGINS!.split(","),
			methods: ["GET", "POST", "PUT", "DELETE"],
			credentials: true,
		}),
	)

	// Mount Better Auth at /api/auth/*
	app.all("/api/auth/*splat", toNodeHandler(auth))

	// Serve generated HLS streams + poster art. Mounted before the dev latency
	// middleware so video segments are not artificially delayed.
	app.use(
		"/media",
		express.static(path.resolve(import.meta.dirname, "../media"), {
			setHeaders: (res, filePath) => {
				if (filePath.endsWith(".m3u8")) {
					res.setHeader("Content-Type", "application/vnd.apple.mpegurl")
					res.setHeader("Cache-Control", "no-store")
				} else if (filePath.endsWith(".ts")) {
					res.setHeader("Content-Type", "video/mp2t")
				}
			},
		}),
	)

	app.use(express.json())

	// Simulate network latency in development only.
	if (process.env.NODE_ENV === "development") {
		app.use((_req, _res, next) => {
			setTimeout(() => next(), 500)
		})
	}

	// Sample protected route backed by the Better Auth session.
	app.get("/api/session", async (req, res) => {
		const session = await auth.api.getSession({
			headers: req.headers,
		})
		res.json(session)
	})

	app.use("/api/movies", movies)

	app.listen(port, () => {
		logger.info(`Server is running on port ${port}...`)
	})
}

main()
	.then(() => {
		logger.info(`Server started successfully.`)
	})
	.catch((error) => {
		logger.error(error, "Error starting the server:")
		process.exit(1)
	})
