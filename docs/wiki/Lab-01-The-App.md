# Lab 01 — The App

Run the demo app on your own machine, read its code until you understand every line, make your first change, and prove the change with a test.

> **Purpose:** know the thing you are about to deliver, and make a change to it with your own hands.

| Time | Level | You need first |
| --- | --- | --- |
| About 1 hour | Novice | Lab 00 done (toolchain installed and verified). |

## What it teaches

- What the Friday App is: two endpoints, `/` and `/health`, and a version string that makes a deploy visible.
- How the version flows from an environment variable into the page and the health endpoint — the same mechanism the Docker image and the pipeline use later.
- How to run a Flask app and its pytest suite locally.

## The app

Full details — endpoints, version string, and what "healthy" looks like — are on [The Reference App](The-Reference-App).

## Full steps

The complete steps live in the repository: [labs/01-the-app/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/01-the-app/README.md). The short version: read `app/app.py` and the tests, run the app, run the tests, change the homepage tagline, bump the default version to `1.0.1`, run the tests again, commit and push to your fork.

## What success looks like

- The homepage shows your tagline and version `1.0.1`.
- `curl http://127.0.0.1:5000/health` returns `{"status": "ok", "version": "1.0.1", "sha": "dev"}`.
- `python3 -m pytest app/tests -v` shows 5 passed.
- Your change is committed and pushed to your fork.

## Common gotchas

- **The version did not change.** The version comes from `APP_VERSION` if it is set, and from the default in `app/app.py` if it is not. If you set the variable in one shell and run the app in another, the app sees the default.
- **Tests fail after your change.** Read the failing assertion: the tests check that the version flows into the page and the health endpoint. A mistake in `app/app.py` shows up here before it ever reaches a server.
- **Port 5000 is already in use.** Another copy of the app is still running — stop it before starting a new one.

**Next:** [Lab 02 — First Pipeline](Lab-02-First-Pipeline)
