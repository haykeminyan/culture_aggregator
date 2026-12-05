#!/bin/bash
# Keeps the site up while deploying: the old container serves visitors (and Googlebot)
# while the new image builds, then is swapped for the new one in a few seconds.
# Stopping first (`docker compose down`) left the site down for the whole build, and
# Search Console counted those minutes as "Server error (5xx)".
set -e
COMPOSE="docker compose -f docker-compose.yaml -f docker-compose.prod.yaml"
git pull
$COMPOSE build
$COMPOSE up -d
docker image prune -f                         # удаляем только старые (dangling) образы, базовый python остаётся
docker builder prune -f --filter until=168h   # чистим build cache старше недели, свежий кэш pip/слоёв остаётся
