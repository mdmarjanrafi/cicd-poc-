# ===========================================
# TaskFlow Todo App - Production Dockerfile
# ===========================================
# Multi-stage build for optimized image size and security
#
# Stages:
# 1. Build stage: Compiles TypeScript and builds production assets
# 2. Production stage: Serves static files via Nginx
# ===========================================

# ------------------------------
# Stage 1: Build
# ------------------------------
FROM node:20-alpine AS builder

# Security: Run as non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nextjs -u 1001

WORKDIR /app

# Copy package files first for better caching
COPY package*.json ./

# Install dependencies with clean install
RUN npm ci --only=production=false && \
    npm cache clean --force

# Copy source files
COPY . .

# Build arguments for environment variables (secure build-time injection)
ARG VITE_SUPABASE_URL
ARG VITE_SUPABASE_ANON_KEY

# Set environment variables for build
ENV VITE_SUPABASE_URL=$VITE_SUPABASE_URL
ENV VITE_SUPABASE_ANON_KEY=$VITE_SUPABASE_ANON_KEY

# Build production bundle
RUN npm run build

# ------------------------------
# Stage 2: Production
# ------------------------------
FROM nginx:alpine AS runner

# Security: Install minimal packages, remove cache
RUN apk add --no-cache tzdata && \
    rm -rf /var/cache/apk/*

# Security: Create non-root user for nginx
RUN addgroup -g 1001 -S appuser && \
    adduser -S appuser -u 1001 -G appuser

# Security: Set proper permissions
RUN chown -R appuser:appuser /var/cache/nginx && \
    chown -R appuser:appuser /var/log/nginx && \
    chown -R appuser:appuser /etc/nginx/conf.d && \
    touch /var/run/nginx.pid && \
    chown -R appuser:appuser /var/run/nginx.pid

WORKDIR /app

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy built assets from builder stage
COPY --from=builder --chown=appuser:appuser /app/dist /usr/share/nginx/html

# Copy nginx configuration
COPY --chown=appuser:appuser nginx.conf /etc/nginx/nginx.conf

# Expose port (non-privileged)
EXPOSE 3000

# Security: Run as non-root user
USER appuser

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:3000/ && echo "OK" || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
