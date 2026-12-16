#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

FILE=./shortly.pid

if [[ ! -f "$FILE" ]]; then
    echo "Shortly is not running (no pid file)"
    exit 0
elif [[ ! -s "$FILE" ]]; then
    echo "PID file is empty" >&2
    exit 1
elif [[ ! -r "$FILE" ]]; then
    echo "PID file is not readable" >&2
    exit 1
fi

PID=$(cat "$FILE")

if ! kill -0 "$PID" 2>/dev/null; then
    echo "Process already dead" >&2
    rm -f "$FILE"
    echo "Removed stale PID file" >&2
    exit 0
else
    kill "$PID"
    echo "Stopped Shortly (PID $PID)"
    rm -f "$FILE"
    echo "Removed PID file"
    exit 0
fi
