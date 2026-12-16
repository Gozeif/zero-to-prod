# 01: stop.sh reports "Stopped" before the app has exited

**Module:** 1 (Baseline)
**Date:** 2026-12-16
**Status:** Open (found in code review, not yet reproduced)

## What happened
Found while reviewing `scripts/stop.sh`, before it caused a visible failure.
`stop.sh` runs `kill "$PID"`, then immediately prints "Stopped Shortly" and
deletes `shortly.pid`.

TODO: reproduce with `./scripts/stop.sh && ./scripts/start-bg.sh` and paste
what `shortly.log` shows (expected: "address already in use" on some runs).

## Why it happened
`kill` only *sends* a signal (SIGTERM) and returns straight away. It does not
wait for the process to exit. uvicorn needs a moment to shut down, and until it
has, it still holds port 8000. So `stop.sh` can claim success, and remove the
only record of the PID, while the app is still running. A `start-bg.sh` right
after can then fail to bind the port, or the old process can linger untracked.

## How it was fixed (or how a later module will fix it)
Planned: after `kill`, loop until `is_running "$PID"` returns false, with a time
limit (for example 10 seconds). If it's still alive after that, report an error
(or escalate to `kill -9`), and only then remove the pid file.

Later modules: Docker (`docker stop`) and Kubernetes have this built in. They
send SIGTERM, wait a grace period, then force-kill with SIGKILL.

## What I learned
TODO
