# Lab 03 — Images and Registries

## Objective

Put the Docker image somewhere a server can fetch it: push it to the GitHub
Container Registry (GHCR), tagged by the commit that built it, and pull a
specific version back down.

## What you will learn

- What a container registry is, and why the image does not live in Git
- The difference between a tag and a digest
- A versioning scheme that makes every build identifiable and rollback
  possible

## Prerequisites

- Lab 02 done: the pipeline builds the image on every push
- `gh` authenticated (Lab 00)

## Concepts

### Image, tag, digest

A Docker image is a packed filesystem plus metadata. A **registry** is a
server that stores images — GHCR is GitHub's, and it is free for public
images. You refer to an image by name and **tag**:

```text
ghcr.io/<owner>/friday-app:sha-a1b2c3d
```

- The **tag** is a label. Tags move: `latest` can point at a different
  image tomorrow.
- The **digest** (`sha256:...`) is the image's content hash. Digests never
  move. When you need to know *exactly* which build is running, use the
  digest or a tag that contains the commit SHA.

### The versioning scheme this project uses

| Tag | What it means | When it is set |
| --- | --- | --- |
| `sha-<short-sha>` | The exact commit this image was built from | Every build, Lab 03 |
| `latest` | The newest image from `main` | Every push to `main`, Lab 03 |
| `staging` | The build currently in staging | Every push to `main`, Lab 04 |
| `stable` | The build currently in production | Only by promotion, Lab 04 |

Two rules follow from the table:

1. **Never deploy `latest` to production.** It moves under you, so you can
   never say which code is live. Deploy a `sha-` tag or `stable`.
2. **Promotion retags, never rebuilds.** The image that passed staging is
   the image that goes to production. Rebuilding could produce a different
   image, and then staging proved nothing.

### Where the registry login comes from

In the pipeline, the login uses `GITHUB_TOKEN` — a token GitHub creates
fresh for every workflow run. It can push to GHCR because the workflow
declares `packages: write` permission. You never create, paste, or store
this token; GitHub manages it. On your own machine, the lab uses the token
from `gh auth token` instead.

## Steps

### 1. Set your registry owner once

The image name includes your GitHub username. Set it in your shell:

```bash
export GHCR_OWNER=$(gh api user --jq .login)
echo $GHCR_OWNER
```

Keep this shell open for the lab, or add the export to your shell profile.

### 2. Build and tag the image locally

From the repository root:

```bash
SHORT_SHA=$(git rev-parse --short HEAD)
docker build -f app/Dockerfile -t friday-app:sha-$SHORT_SHA .
docker images friday-app
```

You should see your image tagged `sha-<short-sha>`. The tag names the
exact commit it was built from — check that the short SHA matches
`git rev-parse --short HEAD`.

### 3. Replace the pipeline with the registry version

This lab's `pipeline.yml` adds a second job, `publish`, to the pipeline
from Lab 02. It runs only on pushes to `main` (not on pull requests), logs
in to GHCR, builds the image, and pushes the `sha-` tag and `latest`:

```bash
cp labs/03-images-and-registries/pipeline.yml .github/workflows/pipeline.yml
git add .github/workflows/pipeline.yml
git commit -m "Lab 03: publish image to GHCR"
git push
```

Open the Actions tab and watch the `publish` job. It logs in to GHCR with
`GITHUB_TOKEN`, builds once, and pushes two tags. Note the permissions
block at the top of the file:

```yaml
permissions:
  contents: read
  packages: write
```

Without `packages: write`, the push fails with a 403. The pipeline asks for
exactly the permissions it needs and no more.

### 4. Pull a specific version back

Wait for the run to go green, then pull the exact image the pipeline
pushed — using the short SHA of the commit you just pushed:

```bash
SHORT_SHA=$(git rev-parse --short HEAD)
docker pull ghcr.io/$GHCR_OWNER/friday-app:sha-$SHORT_SHA
docker run -d --name friday-pull -p 5000:5000 ghcr.io/$GHCR_OWNER/friday-app:sha-$SHORT_SHA
curl http://127.0.0.1:5000/health
docker stop friday-pull && docker rm friday-pull
```

Expected output:

```json
{"sha": "dev", "status": "ok", "version": "1.0.1"}
```

The `sha` field says `dev` because the image was built without a `GIT_SHA`
build argument — the pipeline passes the commit SHA in Lab 04. What matters
here is that the version is `1.0.1`, the version you set in Lab 01, and
that you pulled it by an exact tag rather than by `latest`.

Record the tags you pushed in `pushed-tags.txt` in this directory — your
own record of what exists in the registry.

### 5. Make the package public

GHCR packages start private. Open your package page
(`https://github.com/users/<your-username>/packages/container/friday-app`),
go to **Package settings**, and set visibility to **Public**. Until you do,
anyone without your login — including a second machine of yours — gets a
401 pulling it.

### 6. Try a tag that does not exist

```bash
docker pull ghcr.io/$GHCR_OWNER/friday-app:sha-0000000
```

Docker answers `manifest unknown` — the registry has no image with that
tag. That error is the registry telling you the truth: tags are exact, and
a typo is a different image. This is why Lab 04 promotes by retagging a
known-good image instead of typing a tag from memory.

## Expected output

- The `publish` job on `main` is green and pushes two tags
- `docker pull ghcr.io/$GHCR_OWNER/friday-app:sha-<short-sha>` succeeds and
  the container's `/health` returns version `1.0.1`
- Pulling a nonexistent tag fails with `manifest unknown`
- The package is public

## Check your work

- [ ] You can explain the difference between a tag and a digest
- [ ] The pipeline pushed a `sha-` tag for your latest commit on `main`
- [ ] You pulled that exact tag and ran it locally
- [ ] You can say why `latest` must never be deployed to production
