#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

rc=0
PID=$(get_pid) || rc=$?

case "$rc" in
    0)
        if ! is_running "$PID"; then
            echo "Process already dead" >&2
            rm -f "$PID_FILE"
            echo "Removed stale PID file" >&2
            exit 0
        else
            kill "$PID"
            echo "Stopped Shortly (PID ${PID})"
            rm -f "$PID_FILE"
            echo "Removed PID file"
            exit 0
        fi
        ;;
    1)
        echo "PID file: not found"
        exit 0
        ;;
    2)
        echo "PID file: empty" >&2
        exit 1
        ;;
    3)
        echo "PID file: not readable" >&2
        exit 1
        ;;
    *)
        echo "unexpected error (code $rc)" >&2
        exit 1
        ;;
esac
