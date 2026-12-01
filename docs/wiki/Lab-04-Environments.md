# Lab 04 — Environments

Give the app two places to live — staging and production — and make promotion the only way code reaches production.

> **Purpose:** staging proves a build; production only ever receives a build staging already proved.

| Time | Level | You need first |
| --- | --- | --- |
| 1–2 hours | Intermediate | Lab 03 done (the pipeline publishes `sha-` tags to GHCR). |

## What it teaches

- What a GitHub environment is, and what protection rules do — especially the approval gate on production.
- The promotion pattern: retag the tested image, never rebuild it. If the pipeline rebuilt the image, the thing in production would not be the thing staging tested.
- Why a human approval sits between staging and production, and how a pipeline waits for one.

## Full steps

The complete steps live in the repository: [labs/04-environments/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/04-environments/README.md). The short version: create `staging` and `production` environments in your fork, put a required reviewer on `production`, install `deploy.yml`, push, watch staging deploy and smoke-test, approve production, and run both environments locally on ports 8080 and 80.

## What success looks like

- The `deploy-staging` job is green and its log shows a healthy `/health` response.
- The run paused for approval before `deploy-prod`, and you approved it.
- The `deploy-prod` job retagged the tested image as `stable`.
- Staging answers on port 8080, production on port 80, both with the same version.

## Common gotchas

- **The run never pauses for approval.** The reviewer must be set on the `production` environment, not on the workflow. Check Settings → Environments → production → Required reviewers.
- **The prod job runs without staging.** It cannot — `deploy-prod` has `needs: deploy-staging`. If staging failed, the pipeline stops there. That wall is the feature.
- **`GHCR_OWNER` is unset.** The Compose files build the image name from that variable. Export it first: `export GHCR_OWNER=$(gh api user --jq .login)`.
- **Port 80 is already in use.** Another service on your machine owns it. Stop that service, or run the production Compose file with a different published port for the check.

**Next:** [Lab 05 — Deploy Strategies](Lab-05-Deploy-Strategies)
