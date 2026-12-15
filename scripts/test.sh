#!/usr/bin/env bash
# Run the automated tests.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

exec "$VENV_BIN/python" -m pytest -v "$@"
