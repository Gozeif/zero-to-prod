# zero-to-prod

One small backend service, taken from "runs on my laptop" to a monitored,
self-healing deployment, one layer at a time. Each layer is added only after
the previous setup visibly breaks, and every break gets a short write-up.

The service is **Shortly**, a minimal link shortener (FastAPI + SQLite). The
app is intentionally boring; the operations around it are the point.

## Roadmap

| Module | Adds | Status |
|---|---|---|
| 1. Baseline | Python app, Bash scripts, tests | In progress |
| 2. Containers | Docker, Docker Compose, Postgres | Planned |
| 3. CI/CD | GitHub Actions, container registry | Planned |
| 4. Orchestrate and observe | Kubernetes (k3d), Prometheus, Grafana | Planned |

Everything runs locally or on free tiers. Budget: $0.

## Quick start

Requires Python 3.11+ and Bash (on Windows, use Git Bash).

```bash
./scripts/setup.sh    # create .venv and install dependencies
./scripts/test.sh     # run the tests
./scripts/run.sh      # start the app on http://127.0.0.1:8000
./scripts/smoke.sh    # in a second terminal: poke the running app
```

Interactive API docs: http://127.0.0.1:8000/docs

## API

| Method | Path | What it does |
|---|---|---|
| `GET` | `/health` | Liveness and database check |
| `POST` | `/links` | Body `{"url": "https://..."}`, returns a short code |
| `GET` | `/{code}` | Redirects to the original URL and counts the hit |
| `GET` | `/links/{code}` | Shows the link and its hit count |

## What broke, and why

Write-ups for each failure live in [`docs/postmortems/`](docs/postmortems/).
Module guides live in [`docs/`](docs/).
