# Multi-stage Dockerfile for Life Light NestJS Application

# ============================================
# Stage 1: Builder
# ============================================
FROM node:24-alpine AS builder

LABEL maintainer="life light <kaopiz-solutions@kaopiz.com>"
LABEL description="Builder stage for life light"

ENV NODE_OPTIONS="--max-old-space-size=4096"

WORKDIR /app

# Copy everything
COPY . .

# Install dependencies (with cache optimization)
RUN npm ci

# Compile TypeScript
RUN npm run build

# Remove devDependencies so runtime only gets production packages
RUN npm prune --omit=dev

# Run tests (optional - comment out if tests are not ready)
# RUN npm run test:cov

# ============================================
# Stage 2: Runtime
# ============================================
FROM node:24-alpine

LABEL maintainer="life light <kaopiz-solutions@kaopiz.com>"
LABEL description="life light"
LABEL version="1.0.0"

ENV NODE_OPTIONS="--max-old-space-size=512"

WORKDIR /app

# Install dumb-init for proper signal handling
RUN apk add --no-cache dumb-init

# Set environment to production
ENV NODE_ENV=production

# Copy built application from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3000/health', (r) => {if (r.statusCode !== 200) throw new Error(r.statusCode)})"

# Expose port
EXPOSE 3000

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]

# Start application
CMD ["node", "dist/main.js"]
