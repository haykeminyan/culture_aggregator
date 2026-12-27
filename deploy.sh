#!/bin/bash
set -Eeuo pipefail

COMPOSE="docker compose -f docker-compose.yaml -f docker-compose.prod.yaml"

# Pull latest changes
git pull --ff-only

# Build images while existing containers continue serving
$COMPOSE build

# Update application and other services
$COMPOSE up -d

# Recreate only Nginx to refresh bind-mounted configuration
$COMPOSE up -d --no-deps --force-recreate nginx

# Verify Nginx configuration
docker exec culture_aggregator_nginx nginx -t

# Cleanup dangling images
docker image prune -f

# Remove build cache older than 7 days
docker builder prune -f --filter until=168h