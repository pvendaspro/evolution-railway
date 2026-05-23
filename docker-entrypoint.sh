#!/bin/bash
set -e

DB_URL="${DATABASE_URL:-postgresql://postgres:${POSTGRES_PASSWORD}@${POSTGRES_HOST:-postgres.railway.internal}:${POSTGRES_PORT:-5432}/${POSTGRES_DB:-railway}}"

mkdir -p /app /app/prisma

cat > /app/.env <<EOF
DATABASE_PROVIDER=${DATABASE_PROVIDER:-postgresql}
DATABASE_ENABLED=${DATABASE_ENABLED:-true}
DATABASE_URL=${DB_URL}
AUTHENTICATION_API_KEY=${AUTHENTICATION_API_KEY:-}
AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES=${AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES:-true}
LOG_LEVEL=${LOG_LEVEL:-ERROR}
LOG_COLOR=${LOG_COLOR:-true}
LOG_BAILEYS=${LOG_BAILEYS:-false}
DEL_INSTANCE=${DEL_INSTANCE:-false}
LANGUAGE=${LANGUAGE:-pt-BR}
QRCODE_LIMIT=${QRCODE_LIMIT:-30}
EOF

cp /app/.env /app/prisma/.env

sed -i 's|url\s*=\s*"[^"]*"|url = env("DATABASE_URL")|g' /app/prisma/postgresql-schema.prisma 2>/dev/null || true

export DATABASE_URL="${DB_URL}"

echo "[entrypoint] DATABASE_URL=${DATABASE_URL:0:60}..."
echo "[entrypoint] Running migrations..."
cd /app
npx prisma migrate deploy --schema ./prisma/postgresql-schema.prisma 2>&1 || echo "[entrypoint] Migrations skipped"

echo "[entrypoint] Starting server..."
exec node dist/server.js
