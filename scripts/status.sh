#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

#boolean flags
PROCESS_OK=1 #checks process
REQUEST_OK=1 #checks connection to service

FILE=./shortly.pid

if [[ ! -f "$FILE" ]]; then
    echo "Shortly is not running (no pid file)" >&2
    PROCESS_OK=0
elif [[ ! -s "$FILE" ]]; then
    echo "PID file: empty" >&2
    PROCESS_OK=0
elif [[ ! -r "$FILE" ]]; then
    echo "PID file: not readable" >&2
    PROCESS_OK=0
else
    PID=$(cat "$FILE")
    if ! kill -0 "$PID" 2>/dev/null; then
        echo "Process: dead" >&2
        PROCESS_OK=0
    fi
fi

if (( PROCESS_OK )); then
    echo "Process: running (PID $PID)"
fi

BASE="${1:-http://127.0.0.1:8000}"
if curl -fs --max-time 30 "$BASE/health" -o /dev/null; then
    echo "Health: ok"
else
    echo "Health: failing" >&2
    REQUEST_OK=0
fi

if ! (( PROCESS_OK && REQUEST_OK )); then
    exit 1
else
    exit 0
fi
