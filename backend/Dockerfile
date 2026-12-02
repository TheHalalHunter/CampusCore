# ─── Build stage ─────────────────────────────────────────────────────────────
FROM node:22-alpine AS builder

WORKDIR /app

# Install build tools needed for native modules
RUN apk add --no-cache python3 make g++

# Install ALL dependencies (including devDeps for nest build)
COPY package*.json ./
RUN npm ci

# Copy source and compile TypeScript
COPY . .
RUN npm run build

# Verify dist was created
RUN ls -la /app/dist/src/ && echo "Build successful"

# ─── Production stage ─────────────────────────────────────────────────────────
FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

# Install build tools for native modules
RUN apk add --no-cache python3 make g++

# Install production dependencies only
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts

# Copy compiled output from builder stage
COPY --from=builder /app/dist ./dist

# Verify dist was copied
RUN ls -la /app/dist/src/ && echo "Copy successful"

# Expose port
EXPOSE 3000

CMD ["node", "dist/src/main.js"]
