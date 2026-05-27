#!/bin/sh
set -e

echo "Building frontend..."
BASE_PATH=/ pnpm --filter @workspace/materion run build

echo "Building API server..."
pnpm --filter @workspace/api-server run build

echo "Starting production server..."
PORT=${PORT:-80} NODE_ENV=production pnpm --filter @workspace/api-server run start
