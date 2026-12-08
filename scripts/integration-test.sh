#!/usr/bin/env bash
# Prueba de integración de punta a punta: app real (simulador/emulador) + backend real.
#
# Uso: scripts/integration-test.sh <id-del-dispositivo> [archivo-de-prueba]
#      KEEP_STORAGE=1 scripts/integration-test.sh <id>   (conserva los archivos subidos)
#      scripts/integration-test.sh <id> integration_test/chat_flow_test.dart   (solo una)
#   (lista de dispositivos: flutter devices)
#
# Usa la base docagents_test y un backend temporal en el puerto 3001,
# así que no toca tus datos de desarrollo.
set -euo pipefail

DEVICE="${1:?Indica el id del dispositivo (ver: flutter devices)}"
TARGET="${2:-integration_test}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT=3001
TEST_DB_URL="postgresql://docagents:docagents@localhost:5432/docagents_test"

# El emulador de Android ve la Mac en 10.0.2.2; el simulador de iOS, en localhost.
if flutter devices 2>/dev/null | grep "$DEVICE" | grep -qi android; then
  API_URL="http://10.0.2.2:$PORT"
else
  API_URL="http://localhost:$PORT"
fi

echo "▶ Postgres"
docker compose -f "$ROOT/docker-compose.yml" up -d --wait postgres

echo "▶ Base de pruebas limpia y migrada"
(cd "$ROOT/apps/backend" && DATABASE_URL="$TEST_DB_URL" npx prisma migrate deploy >/dev/null)
docker exec docagents-postgres psql -U docagents -d docagents_test -q \
  -c 'TRUNCATE "sources", "agents", "refresh_tokens", "users" CASCADE'

echo "▶ Backend de pruebas en :$PORT"
(cd "$ROOT/apps/backend" && npm run build >/dev/null)
BACKEND_LOG="${TMPDIR:-/tmp}/docagents-integration-backend.log"
# Se lanza desde apps/backend para que Nest encuentre su .env; `exec` deja el PID de node.
# Archivos de la prueba en una carpeta temporal propia: no toca apps/backend/storage.
STORAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/docagents-integration-storage.XXXXXX")"
# Spec 003: worker encendido, IA falsa (sin costo) y tiempos cortos para que la prueba sea ágil.
(cd "$ROOT/apps/backend" && DATABASE_URL="$TEST_DB_URL" PORT=$PORT AUTH_THROTTLE_LIMIT=1000 \
  STORAGE_DIR="$STORAGE_DIR" AI_PROVIDER=fake ANTHROPIC_API_KEY= INGESTION_WORKER_ENABLED=true \
  INGESTION_POLL_MS=500 ANALYSIS_DEBOUNCE_MS=500 \
  exec node dist/main.js) >"$BACKEND_LOG" 2>&1 &
BACKEND_PID=$!
# KEEP_STORAGE=1 conserva los archivos subidos para inspeccionarlos.
cleanup() {
  kill "$BACKEND_PID" 2>/dev/null || true
  if [ -n "${KEEP_STORAGE:-}" ]; then
    echo "▶ Archivos del backend de pruebas en: $STORAGE_DIR"
  else
    rm -rf "$STORAGE_DIR"
  fi
}
trap cleanup EXIT

for _ in $(seq 1 30); do
  curl -s -o /dev/null "http://localhost:$PORT/auth/me" && break
  sleep 1
done
if ! curl -s -o /dev/null "http://localhost:$PORT/auth/me"; then
  echo "✖ El backend de pruebas no arrancó. Log: $BACKEND_LOG" >&2
  tail -20 "$BACKEND_LOG" >&2
  exit 1
fi

echo "▶ Prueba de integración en $DEVICE ($API_URL)"
cd "$ROOT/apps/mobile"
flutter test "$TARGET" -d "$DEVICE" --dart-define=API_BASE_URL="$API_URL"
