# Lab 04 — Environments

## Objective

Give the app two places to live — staging and production — and make
promotion the only way code reaches production. Staging proves a build;
production only ever receives a build staging already proved.

## What you will learn

- What a GitHub environment is, and what protection rules do
- The promotion pattern: retag the tested image, never rebuild it
- Why production deploys need a human approval, and how to ask for one

## Prerequisites

- Lab 03 done: the pipeline publishes `sha-` tags to GHCR
- `GHCR_OWNER` set in your shell (Lab 03, step 1)

## Concepts

### Staging and production

- **Staging** is a copy of production: same image, same shape, different
  port, no real users. Its job is to catch what the tests missed.
- **Production** is the real thing. Its job is to stay up.

Both environments run the same image format — the only differences are the
tag they pull and the port they listen on:

| Environment | Image tag | Port |
| --- | --- | --- |
| staging | `friday-app:staging` | 8080 |
| production | `friday-app:stable` | 80 |

### Promotion, not rebuilding

The pipeline builds the image once and pushes two tags: `sha-<short-sha>`
and `staging`. The staging deploy smoke-tests `staging`. If it passes, a
human approves, and the pipeline retags the *same* `sha-` image as
`stable`. Production then pulls `stable`.

Nothing is rebuilt between staging and production. If the pipeline rebuilt
the image, the thing in production would not be the thing staging tested,
and the staging check would be worthless. The tag is the proof: `stable`
points at the exact image staging proved.

### The approval gate

GitHub **environments** are named deployment targets with their own rules.
This lab creates two — `staging` and `production` — and puts a rule on
`production`: a deployment cannot proceed until a named reviewer approves
it. The pipeline pauses at that step and waits. No approval, no production
deploy — even if every test passed. That pause is the point: it is the one
place where a human is allowed to say "not yet".

## Steps

### 1. Create the environments

In your fork on GitHub, go to **Settings → Environments → New environment**
and create one named `staging`. Create a second named `production`. On
`production`, click **Required reviewers** and add your own username, then
save. Staging gets no reviewers — anything that passes the tests may go
there automatically.

### 2. Read the deploy workflow

Open `deploy.yml` in this directory. It has three jobs:

1. **build** — builds the image once, pushes `sha-<short-sha>` and
   `staging`.
2. **deploy-staging** — runs in the `staging` environment: pulls
   `staging`, starts it, curls `/health`, stops it. If the health check
   fails, the job fails and the pipeline stops here.
3. **deploy-prod** — runs in the `production` environment, needs
   `deploy-staging` to have passed. It retags the `sha-` image as `stable`,
   pushes it, and smoke-tests `stable`.

Notice the `needs:` lines: `deploy-prod` cannot run unless
`deploy-staging` passed. That is the promotion rule written as code — you
cannot reach production without going through staging first, no matter who
you are or how urgent it feels.

### 3. Install the workflow

```bash
cp labs/04-environments/deploy.yml .github/workflows/deploy.yml
git add .github/workflows/deploy.yml
git commit -m "Lab 04: staging and production environments"
git push
```

Pushing to `main` starts a run. Watch it in the Actions tab.

### 4. Watch staging deploy

The `deploy-staging` job pulls the `staging` image, starts it on the
runner, and curls `/health`. In the job log you should see the health
response with `"status": "ok"`.

Now run staging on your own machine, the way a developer would look at it:

```bash
export GHCR_OWNER=$(gh api user --jq .login)
docker compose -f labs/04-environments/docker-compose.staging.yml pull
docker compose -f labs/04-environments/docker-compose.staging.yml up -d
curl http://127.0.0.1:8080/health
docker compose -f labs/04-environments/docker-compose.staging.yml down
```

Expected output:

```json
{"sha": "dev", "status": "ok", "version": "1.0.1"}
```

The `sha` field says `dev` here because the build job does not pass a
`GIT_SHA` build argument yet — Lab 06's final pipeline does. The version
is what matters: it is the version staging proved.

### 5. Approve production

After `deploy-staging` passes, the run reaches `deploy-prod` and pauses:
the Actions page shows "Review deployments" and waits for you. Click it,
review what is about to deploy — the same `sha-` tag staging just proved —
and approve it.

The job then retags that image as `stable` and smoke-tests it. When the
run goes green, production has a new `stable` image.

### 6. Run production locally

```bash
docker compose -f labs/04-environments/docker-compose.prod.yml pull
docker compose -f labs/04-environments/docker-compose.prod.yml up -d
curl http://127.0.0.1:80/health
docker compose -f labs/04-environments/docker-compose.prod.yml down
```

The homepage at <http://127.0.0.1:80/> shows the version you approved.
Port 80 needs no port number in the URL — that is the small, visible
difference between staging and production.

### 7. Try to skip staging

Look at the workflow: `deploy-prod` has `needs: deploy-staging`. There is
no way to run it without staging passing first — not by re-running the job,
not by pushing directly. If you want to see it, break a test on a branch,
open a pull request, and watch the pipeline stop before staging. That wall
is the feature.

Record what you deployed — which `sha-` tag went to staging, which to
production, and who approved it — in `deploy-report.md` in this directory.

## Expected output

- The `deploy-staging` job is green and its log shows a healthy `/health`
  response
- The run paused for approval before `deploy-prod`, and you approved it
- The `deploy-prod` job retagged the tested image as `stable`
- Staging answers on port 8080, production on port 80, both with the same
  version

## Check your work

- [ ] The `staging` and `production` environments exist in your fork
- [ ] Production requires your approval; staging does not
- [ ] You can say why promotion retags instead of rebuilding
- [ ] Production is running the same `sha-` tag staging proved
