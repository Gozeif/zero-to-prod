#!/usr/bin/env bash
# Create a virtual environment and install dependencies.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

PY="$(find_python)"
echo "Using system Python: $($PY --version)"

if [ ! -d "$VENV" ]; then
  echo "Creating virtual environment in .venv"
  "$PY" -m venv "$VENV"
  source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"   # re-detect bin/ vs Scripts/
fi

"$VENV_BIN/python" -m pip install --upgrade pip >/dev/null
"$VENV_BIN/python" -m pip install -r requirements-dev.txt

echo "Done. Start the app with: ./scripts/run.sh"
