import { betterAuth } from "better-auth"
import { prismaAdapter } from "better-auth/adapters/prisma"
import { bearer } from "better-auth/plugins/bearer"
import { prisma } from "./db"

export const auth = betterAuth({
	appName: "Konjo Shorts",
	database: prismaAdapter(prisma, { provider: "postgresql" }),
	emailAndPassword: {
		enabled: true,
	},
	plugins: [bearer()],
	trustedOrigins: [...process.env.TRUSTED_ORIGINS!.split(",")],
	advanced: {
		useSecureCookies: process.env.NODE_ENV === "production",
	},
})

export type Session = typeof auth.$Infer.Session
