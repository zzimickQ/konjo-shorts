import { PrismaPg } from "@prisma/adapter-pg"
import { PrismaClient } from "../generated/prisma/client"

// Prisma 7 driver adapter URLs use a `prisma+` scheme that the `pg` driver
// cannot parse. Normalize it before handing it to the adapter.
const connectionString = process.env.DATABASE_URL!.replace(
	/^prisma\+postgres/,
	"postgresql",
)

const adapter = new PrismaPg({ connectionString })

export const prisma = new PrismaClient({ adapter })
