# Lab 00 — Setup

Install Git, Docker, Python, and the GitHub CLI, fork the repository, and prove each piece works before you depend on it.

> **Purpose:** a machine you can trust, checked — not assumed.

| Time | Level | You need first |
| --- | --- | --- |
| About 30 minutes | Novice | A Linux machine (or WSL2), a free GitHub account. |

## What it teaches

- What the Deploy on Friday toolchain is and why each piece is there: Docker builds and runs the containers, Python runs the app and the tests, Git carries the code, and the GitHub CLI proves your GitHub login from the terminal.
- How to verify an install instead of assuming it worked — the habit every later lab depends on.

## Full steps

The complete steps live in the repository: [labs/00-setup/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/00-setup/README.md). The short version: install Docker, Python 3.11+, Git, and the GitHub CLI; log in with `gh auth login`; fork the repository; clone your fork; install the Python packages in a virtual environment; then run `bash labs/00-setup/check-env.sh`.

## What success looks like

- `docker run --rm hello-world` prints `Hello from Docker!`.
- `gh auth status` shows you logged in to github.com.
- `bash labs/00-setup/check-env.sh` ends with `10 passed, 0 failed`.

## Common gotchas

- **Docker permission error.** After adding yourself to the `docker` group, log out and back in before the change takes effect.
- **Fork vs clone.** Fork first, then clone *your fork*. Cloning the upstream repository means you cannot push — and every later lab pushes.
- **A FAIL in the check script.** Read the line: it names the missing piece and usually how to fix it. Fix that item, run the script again.

**Next:** [Lab 01 — The App](Lab-01-The-App)
