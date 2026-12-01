# The Reference App

The one app every lab delivers. A small Python Flask web app with two endpoints — built once in [Lab 01 — The App](Lab-01-The-App) and shipped by every lab after it.

> **Purpose:** know exactly what you are delivering before you deliver it.

| Time | Level | You need first |
| --- | --- | --- |
| 15 minutes | Novice | Nothing |

## Diagram

```mermaid
flowchart TB
    classDef app fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef proxy fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You — your laptop or the pipeline]:::you --> GUN[Gunicorn — serves the app on port 5000]:::app
    GUN --> FLASK[Flask — Friday App]:::app
    FLASK --> HOME["/ — homepage with version"]:::app
    FLASK --> HEALTH["/health — JSON status"]:::app
    PROXY[nginx — Lab 05 only, port 80]:::proxy -.-> GUN
```

In Labs 01–04 you talk to the app directly on port 5000. In Lab 05 an nginx proxy sits in front of it on port 80 and decides which copy answers.

## Endpoints

| Endpoint | What it returns |
| --- | --- |
| `/` | A page showing the app version and the build it came from |
| `/health` | JSON: `{"status": "ok", "version": "...", "sha": "..."}` |

The code lives in [`app/app.py`](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/app/app.py), the homepage in [`app/templates/index.html`](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/app/templates/index.html), the tests in [`app/tests/test_app.py`](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/app/tests/test_app.py), and the image definition in [`app/Dockerfile`](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/app/Dockerfile).

## The version string

The version is how a deploy becomes visible. When the version on the homepage changes, new code is live.

- The **version** comes from the `APP_VERSION` environment variable and defaults to `1.0.0`. Lab 01 bumps it to `1.0.1`; the capstone bumps it to `1.1.0` for a new feature.
- The **build identifier** comes from `GIT_SHA` and defaults to `dev` when the app runs outside a container. The pipeline passes the real commit SHA, so a running container always shows exactly which commit it was built from.

Version and build are different things on purpose: the version says what release this is, the SHA says which exact commit. A `stable` tag can point at version `1.0.1` built from any commit — the SHA tells you which one.

## What "healthy" looks like

Run the app and check both endpoints:

```bash
python app/app.py
curl http://127.0.0.1:5000/health
```

Example output:

```json
{"sha": "dev", "status": "ok", "version": "1.0.0"}
```

Healthy means three things:

- `/health` answers HTTP 200 with `"status": "ok"`.
- The version matches the version you expect to be live.
- The homepage shows the same version.

If the app is broken, `/health` answers 503 with `"status": "unhealthy"`. That is not a bug in the app — it is the failure mode on purpose. Lab 05 sets `FORCE_UNHEALTHY=1` to make a deploy fail its health check, so the gate refuses it. Load balancers, health gates, and smoke tests all call this endpoint and look for `"status": "ok"`.

## How to run it

Locally, from the repository root:

```bash
python app/app.py
```

In a container, the image runs it with gunicorn on port 5000:

```bash
docker build -f app/Dockerfile -t friday-app .
docker run -d -p 5000:5000 friday-app
```

Run gunicorn from the repository root — from another directory it cannot find the app module. Inside the container the working directory is `/app`, so it resolves there. The Dockerfile uses `python:3.12-slim` and serves with gunicorn; the slim image has no curl, so the container's health check uses Python's own `urllib` instead.

## How to test it

```bash
python3 -m pytest app/tests -v
```

Five tests, all passing: the homepage shows the version, `/health` returns the expected JSON, defaults apply when no environment is set, a forced-unhealthy app returns 503, and unknown routes return 404.

**Next:** [Lab 00 — Setup](Lab-00-Setup)
