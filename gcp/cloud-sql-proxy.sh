#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/.env.gcp"

PROXY_BIN="${CLOUD_SQL_PROXY:-cloud-sql-proxy}"
INSTANCE_CONN="${INSTANCE_NAME}"

case "${1:-start}" in
  start)
    echo "Iniciando Cloud SQL Auth Proxy (${INSTANCE_CONN} → 127.0.0.1:5432)..."
    $PROXY_BIN "$INSTANCE_CONN" \
      --address=127.0.0.1 \
      --port=5432 \
      --credentials-file="${GOOGLE_APPLICATION_CREDENTIALS:-}" &
    PROXY_PID=$!
    echo "$PROXY_PID" > /tmp/cloud-sql-proxy.pid
    echo "Proxy PID: $PROXY_PID"
    sleep 2
    echo "Conectate con: psql -h 127.0.0.1 -U $DB_USER -d $DB_NAME"
    ;;
  stop)
    if [ -f /tmp/cloud-sql-proxy.pid ]; then
      kill "$(cat /tmp/cloud-sql-proxy.pid)" 2>/dev/null || true
      rm -f /tmp/cloud-sql-proxy.pid
      echo "Proxy detenido"
    else
      echo "No hay proxy corriendo"
    fi
    ;;
  *)
    echo "Uso: $0 {start|stop}"
    exit 1
    ;;
esac
