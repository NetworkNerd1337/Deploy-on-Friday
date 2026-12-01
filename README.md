# Deploy on Friday

Learn CI/CD and DevOps by shipping a real app — safely, on a Friday afternoon.

Deploy on Friday is a set of hands-on labs for **novice to intermediate**
learners. You take one small web app and deliver it — piece by piece, lab by
lab — until a full change (a new feature, a new version, a new config) goes
out through a pipeline, with tests, a scan, a staging check, an approval, and
a way back. Every lab runs against real tools. Nothing here is simulated, and
nothing here costs money.

It is the sequel to
[Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): that
project automated a network; this one automates shipping. The two labs share
the same formula — one thing, progressively delivered, on your laptop — and
the same audience.

## Who this is for

- Developers who deploy by hand (or by hope) and want a pipeline instead.
- Anyone who knows a little Python and wants to learn the delivery side of
  software: building, testing, scanning, and releasing it.
- Anyone curious about DevOps who would rather learn it by shipping a real
  app than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a
laptop and a free GitHub account.

## How it fits together

There is one demo app, and every lab after Lab 01 delivers it:

- **Friday App** — a small Python Flask web app with two endpoints: `/`
  (a page showing the app version) and `/health` (JSON with status and
  version). The version string is how you *see* a deploy land: when the
  version on the page changes, the new code is live.

The labs follow one spine — the same app, progressively delivered:

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00 — Setup](labs/00-setup/README.md) | Install Git, Docker, Python; verify your machine | The toolchain, and how to prove it works |
| [01 — The App](labs/01-the-app/README.md) | Run the demo app locally, change it, test it | The app, Flask basics, pytest |
| [02 — First Pipeline](labs/02-first-pipeline/README.md) | Build your first GitHub Actions workflow | Pipelines, jobs, steps, runners |
| [03 — Images & Registries](labs/03-images-and-registries/README.md) | Push the image to GHCR, tag by commit | Docker images, registries, versioning |
| [04 — Environments](labs/04-environments/README.md) | Staging vs prod, promotion, approval gate | Environments, promotion, manual approval |
| [05 — Deploy Strategies](labs/05-deploy-strategies/README.md) | Blue-green and canary behind nginx | Traffic switching, health gates, rollback |
| [06 — Safety Nets](labs/06-safety-nets/README.md) | Secrets, image scanning, branch protection | Trivy, secrets hygiene, safe failure |
| [Capstone](labs/capstone/README.md) | Ship a real feature on a Friday afternoon | Everything, end to end |

Each lab is self-contained: its own README, its own files, and a "Check your
work" section so you know when you are done.

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Linux (or WSL2 on Windows) | Ubuntu 22.04+ / Debian 12+ recommended | Docker runs natively on Linux; macOS needs a Linux VM or Docker Desktop |
| Docker Engine | 24+ | `docker run hello-world` must work |
| Python | 3.11+ | `python3 --version` |
| Git | any recent | For cloning, branching, and pull requests |
| GitHub account | free | For Actions, GHCR, and environments |
| GitHub CLI (`gh`) | any recent | `gh auth status` must work |

Lab 00 walks through all of this and includes a script that checks each item
and tells you what is missing.

Install the Python packages once:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Cost: $0

Everything here is free. GitHub Actions is free for public repositories.
GitHub Container Registry is free for public images. Flask, Docker, nginx,
and Trivy are free software on your own machine. There is no cloud bill, no
license server, no trial that expires. The reading and the exercises are free
and always will be.

## How to start

```bash
git clone https://github.com/NetworkNerd1337/Deploy-on-Friday.git
cd Deploy-on-Friday
```

Then open [Lab 00 — Setup](labs/00-setup/README.md) and go in order. The labs
build on each other; skipping ahead works, but you will miss the part where
the pieces connect.

## Free, and not for sale

This project exists because the knowledge to ship software should not be
locked behind a paywall or a certification. Nothing here is sold. If it helps
you, the best way to pay it back is to share it with someone who needs it, or
to open an issue when something is wrong — see [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

Found a mistake, a command that failed, or a confusing explanation? Open an
issue — that is how the labs get better. See [CONTRIBUTING.md](CONTRIBUTING.md)
for how. Never paste credentials, tokens, or real IP addresses or hostnames
into an issue.

## License

Apache License 2.0 — see [LICENSE](LICENSE).

Copyright 2026 Ryan Thomas Huff.
