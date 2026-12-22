#!/bin/sh
set -eu
for i in $(seq 1 30); do
  if docker compose exec -T frontend wget -q -T 6 -O - http://127.0.0.1/ | grep -q '/api/status' &&
     docker compose exec -T frontend wget -q -T 6 -O - http://127.0.0.1/api/status | grep -Fx '{"status":"ok","database":"tp","postgres":15}'; then
    exit 0
  fi
  sleep 2
done
docker compose ps
exit 1
