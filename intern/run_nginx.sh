#!/bin/sh
set -eu

site_dir=$(CDPATH= cd -- "$(dirname -- "$0")/site" && pwd)

if docker container inspect web-tinh >/dev/null 2>&1; then
  docker container rm -f web-tinh >/dev/null
fi

docker run -d --name web-tinh --restart unless-stopped \
  -p 8081:80 \
  --mount "type=bind,source=$site_dir,target=/usr/share/nginx/html,readonly" \
  nginx:1.27-alpine
