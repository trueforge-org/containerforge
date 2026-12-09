#!/usr/bin/env bash
set -euo pipefail

# Placeholder defaults so the container can start; override them for real use.
export DATABASE_URL="${DATABASE_URL:-postgresql://linkwarden:placeholder-password@postgresql:5432/linkwarden}"
export NEXTAUTH_URL="${NEXTAUTH_URL:-http://localhost:3000/api/v1/auth}"
export NEXTAUTH_SECRET="${NEXTAUTH_SECRET:-placeholder-change-me-secret}"

# Persistent data lives in /config. /app/linkwarden is read-only at runtime.
mkdir -p /config/data /tmp/next-cache

# Run database migrations, retrying while PostgreSQL starts. Exit non-zero if it never answers.
attempt=0
until npx prisma migrate deploy --schema /app/linkwarden/packages/prisma/schema.prisma; do
  attempt=$((attempt + 1))
  if [ "${attempt}" -ge 30 ]; then
    echo "prisma migrate deploy failed after ${attempt} attempts" >&2
    exit 1
  fi
  sleep 2
done

cd /app/linkwarden

# Replace the upstream sh -c CMD so the supervisor (concurrently) is PID 1 and receives signals.
exec npx concurrently -k "yarn workspace @linkwarden/web start" "yarn workspace @linkwarden/worker start"
