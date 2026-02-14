# ---- Build stage ----
FROM node:20-alpine AS builder
WORKDIR /app

# Ensure predictable builds
ENV NODE_ENV=development

# Install dependencies
COPY package.json package-lock.json ./
RUN npm ci

# Copy source and build frontend
COPY . .
RUN npm run build

# ---- Production stage ----
FROM node:20-alpine AS production
WORKDIR /app

# Use production node environment
ENV NODE_ENV=production
ENV PORT=5000

# Install only production deps
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Copy server and built frontend
COPY --from=builder /app/server ./server
COPY --from=builder /app/dist ./dist

# Healthcheck using the server /health endpoint
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:${PORT}/health || exit 1

# Run as non-root for security
USER node

EXPOSE 5000
CMD ["node", "server/index.cjs"]
