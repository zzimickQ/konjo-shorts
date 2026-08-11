# syntax=docker/dockerfile:1

# ---------- build stage ----------
FROM node:24-bookworm-slim AS build

# Toolchain for any native-module fallback compilation (better-sqlite3, sharp)
# plus openssl/ca-certificates used by the Prisma tooling during generation.
RUN apt-get update \
  && apt-get install -y --no-install-recommends python3 make g++ openssl ca-certificates \
  && rm -rf /var/lib/apt/lists/*

RUN npm install -g pnpm@10

WORKDIR /app

# Install dependencies first (lockfile pinned) so the layer is cached
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# Copy the source, then generate the Prisma client + bundle with esbuild.
# prisma.config.ts reads DATABASE_URL even for `prisma generate`, so provide a
# placeholder — the real value is injected at runtime.
COPY prisma ./prisma
COPY prisma.config.ts ./
COPY tsconfig.json ./
COPY src ./src

ENV DATABASE_URL="postgresql://user:pass@localhost:5432/app"
RUN pnpm build

# Drop dev dependencies (typescript, prisma CLI, esbuild, test tooling) so the
# runtime image only ships what `dist/server.js` imports.
RUN pnpm prune --prod

# ---------- runtime stage ----------
FROM node:24-bookworm-slim AS runtime

# Prisma's engine and the app's TLS stack need openssl + CA certificates.
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl ca-certificates \
  && rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production
ENV PORT=3000

WORKDIR /app

COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/package.json ./package.json
COPY --from=build /app/prisma ./prisma
COPY --from=build /app/prisma.config.ts ./prisma.config.ts

# Mount point for generated HLS streams, posters and thumbnails. Content is
# local-only (gitignored), so it must be provided as a volume at deploy time.
RUN mkdir -p /app/media

EXPOSE 3000

CMD ["node", "dist/server.js"]
