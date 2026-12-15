# Module 1: Baseline

**Goal:** get a working service running by hand, understand every piece of it,
then find out how fragile "running by hand" really is.

**Time:** about 1 to 2 weeks at an hour a day.

## Part A: Get it running (day 1 to 2)

1. Clone the repo and open Git Bash in it.
2. Run `./scripts/setup.sh`, then `./scripts/test.sh`. All 5 tests should pass.
3. Run `./scripts/run.sh`, open http://127.0.0.1:8000/docs and shorten a link
   from the browser.
4. In a second terminal, run `./scripts/smoke.sh`.
5. Read every file in `app/` and `scripts/`. They're short on purpose. For each
   script, be able to explain what `set -euo pipefail`, `source`, `exec` and
   `"${1:-default}"` do. Look them up rather than guessing.

## Part B: Your turn to write Bash (day 3 to 5)

The scripts are a starting point. Add these yourself:

1. **`scripts/start-bg.sh`**: start the app in the background, write its process
   ID to `shortly.pid` and its output to `shortly.log`.
2. **`scripts/stop.sh`**: read `shortly.pid` and stop that process. Make it
   handle "no pid file" and "pid file exists but process is already dead".
3. **`scripts/status.sh`**: print whether the app is running, and whether
   `/health` answers.

Commit each script separately, with a clear commit message.

## Part C: Break it (day 6 onward)

Do each experiment, watch what happens, and write a post-mortem for the ones
that surprise you (copy `docs/postmortems/TEMPLATE.md`). Aim for at least four.

1. **Close the terminal.** Start the app with `run.sh` and close the window.
   What happened to the app? What happens with your `start-bg.sh` version?
   What happens to the background app when you reboot?
   *Later fix:* containers with restart policies (module 2), Kubernetes (module 4).

2. **Start it twice.** Run `run.sh` in two terminals. Read the error. Which
   program is holding the port, and how do you find out? (Try `netstat -ano`
   on Windows or `ss -ltnp` on Linux.)

3. **Delete the database while it runs.** Start the app, delete `shortly.db`,
   then call `/health` and try to shorten a link. Does the health check tell
   the truth? Why not? What would a better health check test?
   *Later fix:* real readiness checks (modules 2 and 4).

4. **"Works on my machine."** Look at `requirements.txt`: no versions are pinned.
   Run `.venv/Scripts/python -m pip freeze` (or `.venv/bin/...`) and note the
   versions. Now imagine a teammate installs next month. What could differ?
   Hint: the test run already prints a deprecation warning from a dependency.
   Try creating the venv with a different Python version if you have one.
   *Later fix:* pinned dependencies and container images (module 2).

5. **Move the data.** Run the app with `SHORTLY_DB_PATH=/tmp/other.db ./scripts/run.sh`.
   Where did your links go? Why is configuration through environment
   variables useful, and why is it also dangerous?

6. **Lock the database.** Make `shortly.db` read-only (`chmod 444 shortly.db`
   or file Properties on Windows) and try to shorten a link. Read the
   traceback in the app's output. Is that output stored anywhere?
   *Later fix:* log collection and monitoring (module 4).

## Done when

- [ ] Tests pass and the smoke test passes
- [ ] You wrote `start-bg.sh`, `stop.sh` and `status.sh`
- [ ] At least four post-mortems are in `docs/postmortems/`
- [ ] You can explain, without notes, why this setup isn't fit for production
