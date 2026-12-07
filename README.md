# Deploy on Friday

Ship a small Flask app through a real pipeline, then ship a change on a Friday afternoon.

You take one small Flask app and push it through a real pipeline: tests, image scans, a staging check, an approval gate, blue-green and canary deploys, and a way back when a release goes sideways. By the capstone you're shipping a feature on a Friday afternoon, which is the one thing everybody says never to do. It's written for novice to intermediate folks. Everything runs on real tools, nothing is simulated, and it costs $0.

## The series

This is one of six labs in the Cloud Ops Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): network automation with Python, Netmiko and Ansible
- **Deploy on Friday** (this repo): CI/CD, shipping a Flask app through a real pipeline
- [State of Confusion](https://github.com/NetworkNerd1337/State-of-Confusion): Terraform and infrastructure as code, against LocalStack
- [Hallucination Station](https://github.com/NetworkNerd1337/Hallucination-Station): LLM apps on local models (RAG, evals, prompt injection)
- [Assume Breach](https://github.com/NetworkNerd1337/Assume-Breach): blue-team detection with Wazuh, Atomic Red Team and Sigma
- [CrashLoopBackOff](https://github.com/NetworkNerd1337/CrashLoopBackOff): Kubernetes, broken on purpose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.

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

- **Friday App**: a small Python Flask web app with two endpoints: `/`
  (a page showing the app version) and `/health` (JSON with status and
  version). The version string is how you *see* a deploy land: when the
  version on the page changes, the new code is live.

The labs follow one spine; the same app, progressively delivered:

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00: Setup](labs/00-setup/README.md) | Install Git, Docker, Python; verify your machine | The toolchain, and how to prove it works |
| [01: The App](labs/01-the-app/README.md) | Run the demo app locally, change it, test it | The app, Flask basics, pytest |
| [02: First Pipeline](labs/02-first-pipeline/README.md) | Build your first GitHub Actions workflow | Pipelines, jobs, steps, runners |
| [03: Images & Registries](labs/03-images-and-registries/README.md) | Push the image to GHCR, tag by commit | Docker images, registries, versioning |
| [04: Environments](labs/04-environments/README.md) | Staging vs prod, promotion, approval gate | Environments, promotion, manual approval |
| [05: Deploy Strategies](labs/05-deploy-strategies/README.md) | Blue-green and canary behind nginx | Traffic switching, health gates, rollback |
| [06: Safety Nets](labs/06-safety-nets/README.md) | Secrets, image scanning, branch protection | Trivy, secrets hygiene, safe failure |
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

Then open [Lab 00: Setup](labs/00-setup/README.md) and go in order. The labs
build on each other; skipping ahead works, but you will miss the part where
the pieces connect.

## Free, and not for sale

This project exists because the knowledge to ship software should not be
locked behind a paywall or a certification. Nothing here is sold. If it helps
you, the best way to pay it back is to share it with someone who needs it, or
to open an issue when something is wrong, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Answers

**Spoiler warning.** This repo has no answer key, so there is no file to avoid. The lab folders hold the working pipeline and Compose files you run, and `labs/capstone/verify.sh` reports pass or fail without giving the fix.

Reading ahead in a lab's README can still give away its steps, so work through the labs in order.

Try each lab on your own first. Using these when you are truly stuck is fine.

## Contributing

Found a mistake, a command that failed, or a confusing explanation? Open an
issue: that is how the labs get better. See [CONTRIBUTING.md](CONTRIBUTING.md)
for how. Never paste credentials, tokens, or real IP addresses or hostnames
into an issue.

## License

Apache License 2.0, see [LICENSE](LICENSE).

Copyright 2026 Ryan Thomas Huff.
