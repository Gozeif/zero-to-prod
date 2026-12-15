#!/usr/bin/env bash
# Start the app in the foreground. Ctrl+C stops it.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8000}"

echo "Starting Shortly on http://$HOST:$PORT  (API docs at /docs)"
exec "$VENV_BIN/python" -m uvicorn app.main:app --host "$HOST" --port "$PORT"
