#!/bin/bash
set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
BACKEND="$ROOT/backend"

PG_CONTAINER="taski-postgres"
PG_USER="postgres"
PG_PASSWORD="postgres"
PG_DB="taski"
PG_PORT=5432

# --- Free port 8000 ---
OCCUPIED=$(lsof -ti tcp:8000 2>/dev/null || true)
if [ -n "$OCCUPIED" ]; then
    echo "[backend] killing process on port 8000..."
    kill "$OCCUPIED" 2>/dev/null || true
    sleep 1
fi

# --- PostgreSQL ---
if sudo docker ps --format "{{.Names}}" | grep -q "^${PG_CONTAINER}$"; then
    echo "[postgres] already running"
elif sudo docker ps -a --format "{{.Names}}" | grep -q "^${PG_CONTAINER}$"; then
    echo "[postgres] starting existing container..."
    sudo docker start "$PG_CONTAINER"
else
    echo "[postgres] creating container..."
    sudo docker run -d \
        --name "$PG_CONTAINER" \
        -e POSTGRES_USER="$PG_USER" \
        -e POSTGRES_PASSWORD="$PG_PASSWORD" \
        -e POSTGRES_DB="$PG_DB" \
        -p "${PG_PORT}:5432" \
        postgres:16
fi

echo "[postgres] waiting for ready..."
until sudo docker exec "$PG_CONTAINER" pg_isready -U "$PG_USER" -d "$PG_DB" -q 2>/dev/null; do
    sleep 1
done
echo "[postgres] ready"

# --- Migrations ---
echo "[backend] running migrations..."
cd "$BACKEND"
.venv/bin/alembic upgrade head

# --- Backend ---
echo "[backend] starting uvicorn on http://127.0.0.1:8000 ..."
.venv/bin/uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
