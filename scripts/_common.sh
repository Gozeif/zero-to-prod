# Shared helpers, sourced by the other scripts. Not meant to be run directly.

# Always work from the repo root, wherever the script was called from.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VENV="$ROOT/.venv"
PID_FILE=./shortly.pid

# Windows (Git Bash) puts venv executables in Scripts/, Linux and macOS in bin/.
if [ -d "$VENV/Scripts" ]; then
  VENV_BIN="$VENV/Scripts"
else
  VENV_BIN="$VENV/bin"
fi

#######################################
# Find a system Python to create the virtual environment with.
# Tries python3, python and py, in that order, and picks the first one found.
# Globals:
#   None
# Arguments:
#   None
# Outputs:
#   stdout: the command name of the Python found, e.g. "python3"
#   stderr: an error message if none is found
# Returns:
#   0 - a Python was found
#   1 - no Python found on PATH
#######################################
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

#######################################
# Gets the process id of the running service
# Globals:
#   PID_FILE: file containing the process id of the service
# Arguments:
#   None
# Outputs:
#   stdout: process id
#   stderr: None
# Returns:
#   0 - process id was found
#   1 - no pid file
#   2 - pid file is empty
#   3 - pid file is not readable
#######################################
get_pid() {
  if [[ ! -f "$PID_FILE" ]]; then
    return 1
  elif [[ ! -s "$PID_FILE" ]]; then
    return 2
  elif [[ ! -r "$PID_FILE" ]]; then
    return 3
  else
    cat "$PID_FILE"
    return 0
  fi
}

#######################################
# Checks if the pid is running
# Globals:
#   None
# Arguments:
#   $1 - PID
# Outputs:
#   stdout: None
#   stderr: None
# Returns:
#   0 - process is running
#   1 - process isn't running
#######################################
is_running() {
  kill -0 "$1" 2>/dev/null
}
