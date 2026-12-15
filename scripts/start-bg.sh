#!/usr/bin/env bash

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

nohup ./scripts/run.sh > shortly.log 2>&1 < /dev/null & disown
UVPID=$!
echo ${UVPID} > shortly.pid

echo "Started Shortly (PID ${UVPID}), logs in shortly.log"