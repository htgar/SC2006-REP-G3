#!/bin/sh
set -e

echo "[entrypoint] Running migrations..."
npx prisma db push

echo "[entrypoint] Starting dev server..."
exec npm run dev
