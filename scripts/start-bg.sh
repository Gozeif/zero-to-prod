#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

if PID=$(get_pid); then
    if is_running "$PID"; then
        echo "Shortly is already running (PID ${PID})" >&2
        exit 0
    else
        echo "Found a stale pid file, the app may have crashed. Check shortly.log, then run stop.sh to clean up" >&2
        exit 1
    fi
fi

nohup ./scripts/run.sh > shortly.log 2>&1 < /dev/null & disown
PID=$!
echo "${PID}" > "$PID_FILE"

echo "Started Shortly (PID ${PID}), logs in shortly.log"
