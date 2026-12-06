# Deploy on Friday

Ship a small Flask app through a real pipeline, then ship a change on a Friday afternoon.

You take one small Flask app and push it through a real pipeline: tests, image scans, a staging check, an approval gate, blue-green and canary deploys, and a way back when a release goes sideways. By the capstone you're shipping a feature on a Friday afternoon, which is the one thing everybody says never to do. It's written for novice to intermediate folks. Everything runs on real tools, nothing is simulated, and it costs $0.

[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/LICENSE) [![CI](https://img.shields.io/github/actions/workflow/status/NetworkNerd1337/Deploy-on-Friday/ci.yml?branch=main&label=CI&style=flat)](https://github.com/NetworkNerd1337/Deploy-on-Friday/actions)

## The series

This is one of six labs in the [Cloud Ops Series](https://ryanthomashuff.com/learning-labs/cloud-ops/). Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick one, start at Lab 00, and go in order.

1. [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): network automation with Python, Netmiko and Ansible
2. **Deploy on Friday** (this repo): CI/CD, shipping a Flask app through a real pipeline
3. [State of Confusion](https://github.com/NetworkNerd1337/State-of-Confusion): Terraform and infrastructure as code, against LocalStack
4. [Hallucination Station](https://github.com/NetworkNerd1337/Hallucination-Station): LLM apps on local models (RAG, evals, prompt injection)
5. [Assume Breach](https://github.com/NetworkNerd1337/Assume-Breach): blue-team detection with Wazuh, Atomic Red Team and Sigma
6. [CrashLoopBackOff](https://github.com/NetworkNerd1337/CrashLoopBackOff): Kubernetes, broken on purpose

## Who this is for

- Developers who deploy by hand (or by hope) and want a pipeline instead.
- Anyone who knows a little Python and wants to learn the delivery side of software: building, testing, scanning, and releasing it.
- Anyone curious about DevOps who would rather learn it by shipping a real app than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a laptop and a free GitHub account.

## Pick a path

| If you are… | Start here |
| --- | --- |
| New to pipelines entirely | [Lab 00: Setup](Lab-00-Setup) (do it first, then [Lab 01: The App](Lab-01-The-App)) |
| A developer who deploys by hand | [Lab 02: First Pipeline](Lab-02-First-Pipeline), then [Lab 03: Images & Registries](Lab-03-Images-and-Registries) |
| Want to understand the app before touching anything | [The Reference App](The-Reference-App) |
| Building your own copy of the labs | [Lab 00: Setup](Lab-00-Setup) |
| Looking something up | [Glossary](Glossary) or [Troubleshooting](Troubleshooting) |
| Want the whole journey in order | [Reading Order](Reading-Order) |

## The labs

One app, progressively delivered. Every lab after Lab 01 delivers the same Friday App.

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00: Setup](Lab-00-Setup) | Install Git, Docker, Python; verify your machine | The toolchain, and how to prove it works |
| [01: The App](Lab-01-The-App) | Run the demo app locally, change it, test it | The app, Flask basics, pytest |
| [02: First Pipeline](Lab-02-First-Pipeline) | Build your first GitHub Actions workflow | Pipelines, jobs, steps, runners |
| [03: Images & Registries](Lab-03-Images-and-Registries) | Push the image to GHCR, tag by commit | Docker images, registries, versioning |
| [04: Environments](Lab-04-Environments) | Staging vs prod, promotion, approval gate | Environments, promotion, manual approval |
| [05: Deploy Strategies](Lab-05-Deploy-Strategies) | Blue-green and canary behind nginx | Traffic switching, health gates, rollback |
| [06: Safety Nets](Lab-06-Safety-Nets) | Secrets, image scanning, branch protection | Trivy, secrets hygiene, safe failure |
| [Capstone](Capstone) | Ship a real feature on a Friday afternoon | Everything, end to end |

## The delivery pipeline

One app, one pipeline, every gate in order. This is the shape every lab builds toward.

```mermaid
flowchart LR
    classDef code fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef live fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You: push a change]:::you --> TEST[Tests run]:::code
    TEST --> SCAN[Trivy scans the image]:::gate
    SCAN --> STAGE[Staging proves the build]:::live
    STAGE --> APPROVE[You approve]:::you
    APPROVE --> CANARY[Canary: 10% of traffic]:::live
    CANARY --> PROD[Production: version 1.1.0 live]:::live
```

See [The Reference App](The-Reference-App) for the app itself: its endpoints, its version string, and what "healthy" looks like.

## Free, and not for sale

This project exists because the knowledge to ship software should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong.

## Where this wiki comes from

These pages live in the repository under `docs/wiki/`, and a workflow (`.github/workflows/wiki.yml`) publishes them here on every push to `main`. That means edits made in the wiki editor are overwritten. To fix a page, edit the file in `docs/wiki/` and open a pull request. See [Maintaining This Wiki](Maintaining-This-Wiki).

**Next:** [The Reference App](The-Reference-App)
