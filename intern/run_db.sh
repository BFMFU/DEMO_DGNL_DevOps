#!/bin/sh
set -eu

if docker container inspect db-thu >/dev/null 2>&1; then
  docker container rm -f db-thu >/dev/null
fi

# Keep the container mount path unchanged when running in Git Bash on Windows.
MSYS2_ARG_CONV_EXCL='type=volume,' docker run -d --name db-thu --restart unless-stopped \
  -p 5433:5432 \
  -e POSTGRES_DB=shoplite -e POSTGRES_USER=shoplite -e POSTGRES_PASSWORD=thu123 \
  --mount type=volume,source=pgdata-thu,target=/var/lib/postgresql/data \
  postgres:16-alpine
