# Deploy on Friday

Ship a small Flask app through a real pipeline, then ship a change on a Friday afternoon.

This wiki is the map: where to start, what each lab covers, and a few reference pages. The full overview, prerequisites and setup notes are in the [README](https://github.com/NetworkNerd1337/Deploy-on-Friday#readme).

[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/LICENSE) [![CI](https://img.shields.io/github/actions/workflow/status/NetworkNerd1337/Deploy-on-Friday/ci.yml?branch=main&label=CI&style=flat)](https://github.com/NetworkNerd1337/Deploy-on-Friday/actions)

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

## Answers

**Spoiler warning.** This repo has no answer key, so there is no file to avoid. The lab folders hold the working pipeline and Compose files you run, and `labs/capstone/verify.sh` reports pass or fail without giving the fix.

Reading ahead in a lab's README can still give away its steps, so work through the labs in order.

Try each lab on your own first. Using these when you are truly stuck is fine.

## The series

This is one of six labs in the Cloud Ops Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): network automation with Python, Netmiko and Ansible
- **Deploy on Friday** (this repo): CI/CD, shipping a Flask app through a real pipeline
- [State of Confusion](https://github.com/NetworkNerd1337/State-of-Confusion): Terraform and infrastructure as code, against LocalStack
- [Hallucination Station](https://github.com/NetworkNerd1337/Hallucination-Station): LLM apps on local models (RAG, evals, prompt injection)
- [Assume Breach](https://github.com/NetworkNerd1337/Assume-Breach): blue-team detection with Wazuh, Atomic Red Team and Sigma
- [CrashLoopBackOff](https://github.com/NetworkNerd1337/CrashLoopBackOff): Kubernetes, broken on purpose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.
