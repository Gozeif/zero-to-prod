#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

#boolean flags
PROCESS_OK=1 #checks process
REQUEST_OK=1 #checks connection to service

rc=0
PID=$(get_pid) || rc=$?

case "$rc" in
    0)
        if ! is_running "$PID"; then
            echo "Process: dead" >&2
            PROCESS_OK=0
        fi
        ;;
    1)
        echo "PID file: not found" >&2
        PROCESS_OK=0
        ;;
    2)
        echo "PID file: empty" >&2
        PROCESS_OK=0
        ;;
    3)
        echo "PID file: not readable" >&2
        PROCESS_OK=0
        ;;
    *)
        echo "unexpected error (code $rc)" >&2
        PROCESS_OK=0
        ;;
esac

if (( PROCESS_OK )); then
    echo "Process: running (PID ${PID})"
fi

BASE="${1:-http://127.0.0.1:8000}"
if curl -fs --max-time 2 "$BASE/health" -o /dev/null; then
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
