# Troubleshooting

Failure modes people actually hit in these labs: the symptom, the likely cause, and what to try. If yours isn't here, open an issue; that's how this page grows.

> **Purpose:** fix it yourself before opening an issue.

| | Time | Level | You need first |
| --- | --- | --- | --- |
| This page | 5 minutes | none | Nothing |

## Setup

- **`docker run hello-world` fails with a permission error.** You were added to the `docker` group but have not logged out and back in since. Log out and back in, then try again.
- **The Docker daemon is not running.** `docker info` fails. Start Docker (or Docker Desktop) and wait for it to be ready before running any lab.
- **`gh auth status` says you are not logged in.** Run `gh auth login` and complete the prompts, then run `gh auth status` again.
- **The check script fails on the clone check.** You cloned the upstream repository instead of your fork. Fork first, then clone your fork.
- **`python3 -m pytest` says no module named `flask`.** The virtual environment is not activated, or the packages were installed into a different one. Run `source .venv/bin/activate` and `pip install -r requirements.txt` again.

## The app

- **Port 5000 is already in use.** Another copy of the app is still running. Stop it (Ctrl-C in its terminal, or find it with `ss -ltnp | grep 5000`) before starting a new one.
- **`ModuleNotFoundError: No module named 'app'` from gunicorn.** Gunicorn was started from the wrong directory. Run it from the repository root; inside the container the working directory is `/app`, so it resolves there.
- **The homepage shows the old version.** The version comes from `APP_VERSION` if it is set, and from the default in `app/app.py` if it is not. Check which one is in effect in the shell or container that is actually running.
- **A test fails after your change.** Read the failing assertion; it names the exact behavior that changed. The tests check that the version flows into the page and the health endpoint.

## The pipeline

- **No run appears in the Actions tab.** The workflow file must be in `.github/workflows/` on the branch you pushed, and you must be looking at the Actions tab on *your fork*, not the upstream repository.
- **The run fails on the first step.** Read the step log. Most first failures are YAML indentation errors, validate the file locally with `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/pipeline.yml'))"`.
- **The test job fails but the tests pass locally.** The runner installs dependencies from `requirements.txt` on a fresh machine. Check that the file lists everything the app and the tests import, and that the Python version matches (`3.12`).
- **The image build fails.** The build context is the repository root and the Dockerfile is `app/Dockerfile`. If you changed the app layout, the build cannot find its files.

## The registry

- **Push fails with 403.** The workflow needs `packages: write` permission; the `permissions` block at the top of the pipeline file declares it. Without it, GHCR refuses the push.
- **Pull fails with 401.** GHCR packages start private. Set the package to Public in its settings, or pull while logged in with `docker login ghcr.io`.
- **`manifest unknown` when pulling a tag.** The registry has no image with that tag, usually a typo in the tag, or the pipeline has not pushed it yet. Tags are exact.
- **The `sha` field in `/health` says `dev`.** The build did not pass a `GIT_SHA` build argument. That is expected until Lab 06's final pipeline, which passes the real commit SHA.

## Environments and deploys

- **The run never pauses for approval.** The reviewer must be set on the `production` environment (Settings → Environments → production → Required reviewers), not on the workflow.
- **The prod job runs without staging.** It cannot: `deploy-prod` has `needs: deploy-staging`. If staging failed, the pipeline stops there.
- **`GHCR_OWNER` is unset.** The Compose files build the image name from that variable. Export it first: `export GHCR_OWNER=$(gh api user --jq .login)`.
- **Port 80 is already in use.** Another service on your machine owns it. Stop that service, or run the production Compose file with a different published port for the check.

## Blue-green, canary, rollback

- **The proxy serves the wrong version.** Check `nginx.conf`: the `upstream app` block names the container currently serving traffic. `switch.sh` rewrites that line and reloads nginx; if you edited the file by hand, make sure the reload happened.
- **The health gate times out.** The gate curls the copy's own port (8001 for blue, 8002 for green). Check the container is up with `docker compose ps`, and check whether `FORCE_UNHEALTHY=1` is still set from the drill.
- **`nginx -s reload` fails.** The config has an error. Run `docker compose exec proxy nginx -t` to see it.
- **The canary counts are not exactly 90/10.** Weights are per-request, not exact. Over twenty requests you will see roughly the split, not precisely it.

## Safety nets

- **The Trivy scan fails.** That is a finding, not a lab failure. Read the table: each row names the package, the installed version, the fixed version, and the CVE. The fix is usually to update the base image or a dependency, rebuild, and scan again.
- **The scan cannot find the image.** The scan job builds with `load: true` so the image exists on the runner. If the build step changes, the scan has nothing to scan.
- **Branch protection does not refuse your push.** Check the rule targets `main`, requires the `test` status check, and blocks force pushes, and push to `main` directly, not to a branch.

**Next:** [Contributing](Contributing)
