# Glossary

Terms a novice will meet in these labs, in plain language.

> **Purpose:** look a term up without leaving the wiki.

| | Time | Level | You need first |
| --- | --- | --- | --- |
| This page | 5 minutes | — | Nothing |

## Delivery

- **Pipeline** — a list of steps that runs automatically when something happens, usually a push. Defined in a YAML file under `.github/workflows/`.
- **Workflow** — one pipeline file. A repository can have several.
- **Job** — one unit of work inside a workflow, run on one runner. Jobs can depend on each other with `needs:`.
- **Step** — one command or one reusable action inside a job. Steps run in order.
- **Runner** — the fresh virtual machine GitHub provides to run a job. Nothing from a previous run survives on it.
- **Action** — a reusable step published by someone else, used with `uses:` — for example `actions/checkout@v7`.
- **Status check** — a job result that branch protection can require before a merge.

## Images and registries

- **Image** — a packed filesystem plus metadata: everything needed to run the app, frozen at build time.
- **Registry** — a server that stores images. GHCR is GitHub's.
- **GHCR** — GitHub Container Registry, at `ghcr.io`. Free for public images.
- **Tag** — a label on an image, like `sha-a1b2c3d` or `latest`. Tags move.
- **Digest** — an image's content hash (`sha256:...`). Digests never move, so they identify an exact build.
- **Build argument** — a value passed to the image build (`--build-arg`), baked into the image at build time.

## Environments and strategies

- **Environment** — a named deployment target in GitHub (here: `staging`, `production`) with its own protection rules.
- **Staging** — a copy of production where a build is proved before it goes live. No real users.
- **Production** — the real thing. The only environment real users touch.
- **Promotion** — moving the exact tested image to production by retagging it, never by rebuilding it.
- **Approval gate** — a rule that pauses a deployment until a named reviewer approves it.
- **Blue-green** — two identical environments; one serves traffic while the other gets the new version, then traffic switches all at once.
- **Canary** — the new version gets a small share of traffic first (here, 10%), watched before the share grows.
- **Rolling deploy** — containers replaced one at a time, each health-checked before the next.
- **Rollback** — returning traffic or the deployment to the previous known-good version.
- **Health check / health gate** — a check (here, `/health`) that must pass before traffic moves or a deploy proceeds.
- **Smoke test** — a quick check that the deployed thing basically works, run right after deploying.
- **Reverse proxy** — a server (here, nginx) that sits in front of the app containers and decides which one answers each request.
- **Upstream** — the app containers behind a reverse proxy, named in its configuration.

## Safety

- **Secret** — a credential the pipeline needs but must never show. Stored encrypted in GitHub, handed to a run as a masked variable.
- **`GITHUB_TOKEN`** — a token GitHub creates fresh for every workflow run. It expires when the run ends.
- **Trivy** — a scanner that checks a container image for known vulnerabilities (CVEs) and reports their severity.
- **CVE** — a published vulnerability in a named piece of software.
- **Branch protection** — rules on a branch (`main` here) that require pull requests, green status checks, approvals, and block force pushes.
- **Postmortem** — a short, blameless write-up after an incident: what happened, why, and what changes so it does not happen again.
- **Blameless** — a postmortem names systems and decisions, never people.

## Measuring

- **DORA metrics** — four numbers for how good a delivery pipeline is: deployment frequency, lead time for changes, change failure rate, and time to restore service. A planned addition, not a lab yet.
- **Feature flag** — a switch that turns a shipped feature on or off without redeploying. A planned addition, not a lab yet.

**Next:** [Troubleshooting](Troubleshooting)
