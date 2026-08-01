#!/bin/sh
# Entrypoint do PocketBase: cria superuser se PB_ADMIN_EMAIL/PB_ADMIN_PASSWORD
# estiverem setadas (só na primeira subida — `superuser upsert` é idempotente),
# depois sobe o servidor na porta do Railway (PORT) com fallback 8090.
set -e

PORT="${PORT:-8090}"

if [ -n "${PB_ADMIN_EMAIL:-}" ] && [ -n "${PB_ADMIN_PASSWORD:-}" ]; then
  echo "→ Criando/atualizando superuser ${PB_ADMIN_EMAIL}..."
  /app/pocketbase superuser upsert "$PB_ADMIN_EMAIL" "$PB_ADMIN_PASSWORD" --dir=/pb_data
fi

echo "→ PocketBase em http://0.0.0.0:${PORT} (dados em /pb_data)"
exec /app/pocketbase serve --http="0.0.0.0:${PORT}" --dir=/pb_data --publicDir=/pb_public --hooksDir=/pb_hooks
