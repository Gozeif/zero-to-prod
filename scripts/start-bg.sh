#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

nohup ./scripts/run.sh > shortly.log 2>&1 < /dev/null & disown
PID=$!
echo ${PID} > "$PID_FILE"

echo "Started Shortly (PID ${PID}), logs in shortly.log"
