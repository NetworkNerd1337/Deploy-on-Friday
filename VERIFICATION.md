# Verification notes

What was checked before this repo was built, how it was checked, and what
could not be tested here. Read this before trusting any lab step that touches
a live container or a GitHub Actions run.

## Checked and confirmed

### The Flask app runs and its tests pass

- **How:** installed the pinned dependencies in a clean virtual environment
  (`flask==3.1.3`, `gunicorn==27.0.1`, `pytest==9.2.0`) and ran
  `python3 -m pytest app/tests -v` from the repository root.
- **Result:** 5 passed in 0.19s — home page shows version and SHA, `/health`
  returns the expected JSON, defaults apply when no environment is set,
  `FORCE_UNHEALTHY=1` returns 503, unknown routes return 404.
- **Also checked live:** started the app with the Flask dev server and
  with gunicorn (`gunicorn --bind 127.0.0.1:5001 app.app:app`). `/` showed
  version `1.0.0` and build `dev`; `/health` returned
  `{"sha": "dev", "status": "ok", "version": "1.0.0"}`. With
  `FORCE_UNHEALTHY=1 APP_VERSION=1.0.1 GIT_SHA=abc1234`, `/health`
  returned `{"sha": "abc1234", "status": "unhealthy", "version": "1.0.1"}`
  with HTTP 503, and the homepage showed `1.0.1`.

### Gunicorn must run from the application root

- **How:** running gunicorn from another directory fails with
  `ModuleNotFoundError: No module named 'app'`; running it from the
  repository root works.
- **Result:** the Dockerfile sets `WORKDIR /app` and copies the code to
  `/app/app/`, so `gunicorn app.app:app` resolves inside the container.
  Locally, run gunicorn from the repository root, or use
  `python app/app.py`. The lab READMEs say so.

### Docker image tags exist

- **How:** queried the Docker Hub API for the tag lists of
  `library/python` and `library/nginx`.
- **Result:** `python:3.12-slim` and `nginx:alpine` both exist. The
  Dockerfile uses `python:3.12-slim`; Lab 05's proxy uses `nginx:alpine`.

### GitHub Actions versions exist

- **How:** queried the GitHub releases API, and where that was rate
  limited, listed tags with `git ls-remote --tags`.
- **Result:** `actions/checkout` latest release is `v7.0.1`,
  `actions/setup-python` is `v7.1.0`, `docker/setup-buildx-action` is
  `v4.4.1`, `docker/login-action` is `v4.8.0`, `docker/build-push-action`
  is `v7.4.0`, and `aquasecurity/trivy-action` is `v0.36.0`. Every
  workflow in this repo pins the major version of one of these releases
  (`@v7`, `@v4`, `@0.36.0`).

### Pinned Python versions exist

- **How:** queried the PyPI JSON API for each package.
- **Result:** Flask `3.1.3`, gunicorn `27.0.1`, pytest `9.2.0` are the
  current releases, and those are the versions pinned in
  `requirements.txt`.

### All YAML and Python files parse

- **How:** `yaml.safe_load` on every `.yml` file and `python3 -m
  py_compile` on every `.py` file; `bash -n` on every `.sh` file.
- **Result:** all files parse. The repo's own CI runs the same checks on
  every push, plus the app test suite.

## Could NOT be tested here

- **Actual container runs.** This machine has no Docker daemon
  (`dockerd` dies on iptables/nft permissions in this sandbox), so no
  image was ever built and no container ever ran. The Dockerfile, the
  Compose files, the nginx configs, and the switch/rollback/health-gate
  scripts are written from the verified documentation and the verified
  image tags above, not from a live run. Any command output shown in a lab
  README is labelled as an example, not a live run.
- **GitHub Actions runs.** No workflow in this repo has ever run on
  GitHub. The workflow YAML parses, the action versions exist, and the
  job/step structure follows the documented schema — but the first live
  run is the learner's. Lab 02 says so plainly.
- **GHCR push and pull.** No image was pushed to or pulled from the GitHub
  Container Registry. The login, tagging, and promotion commands follow
  the documented `docker/login-action` and `docker/build-push-action`
  usage, and the `packages: write` permission the workflows declare is
  what GHCR pushes require.
- **Trivy scan results.** The Trivy action version is verified, and the
  scan step follows the action's documented inputs (`image-ref`, `format`,
  `severity`, `exit-code`). No scan has ever run, so no scan table in any
  lab README is presented as observed output.
- **nginx proxy behavior.** The blue-green and canary configs follow the
  documented nginx `upstream` and `weight` syntax, and the reload
  mechanism (`nginx -s reload`) is documented. The traffic split counts
  shown in Lab 05 are labelled as an example — real counts vary because
  weights are per-request, not exact.
- **The `gh` CLI login flow.** The `gh auth login` and `gh auth status`
  commands are documented; the exact prompts depend on the learner's
  choices and were not observed here.
