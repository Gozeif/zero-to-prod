# Shared helpers, sourced by the other scripts. Not meant to be run directly.

# Always work from the repo root, wherever the script was called from.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VENV="$ROOT/.venv"

# Windows (Git Bash) puts venv executables in Scripts/, Linux and macOS in bin/.
if [ -d "$VENV/Scripts" ]; then
  VENV_BIN="$VENV/Scripts"
else
  VENV_BIN="$VENV/bin"
fi

# Find a system Python to create the venv with.
find_python() {
  for candidate in python3 python py; do
    if command -v "$candidate" >/dev/null 2>&1; then
      echo "$candidate"
      return 0
    fi
  done
  echo "No Python found. Install Python 3.11+ first." >&2
  return 1
}
