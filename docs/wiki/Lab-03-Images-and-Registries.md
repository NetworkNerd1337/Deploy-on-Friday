# Lab 03 — Images & Registries

Put the Docker image somewhere a server can fetch it: push it to the GitHub Container Registry, tagged by the commit that built it, and pull a specific version back down.

> **Purpose:** an image is only useful if you can name the exact build you want — and get it back.

| Time | Level | You need first |
| --- | --- | --- |
| About 1 hour | Novice | Lab 02 done (the pipeline builds the image on every push). |

## What it teaches

- What a container registry is, and why the image does not live in Git.
- The difference between a tag (a movable label) and a digest (the image's content hash, which never moves).
- A versioning scheme — `sha-<short-sha>` for every build, `latest` for the newest from `main` — and the rule that follows from it: never deploy `latest` to production.

## Full steps

The complete steps live in the repository: [labs/03-images-and-registries/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/03-images-and-registries/README.md). The short version: set `GHCR_OWNER` from your GitHub username, build and tag the image locally by short SHA, replace the pipeline with the lab's registry version (it adds a `publish` job that runs only on pushes to `main`), push, then pull the exact `sha-` tag back and run it.

## What success looks like

- The `publish` job on `main` is green and pushes two tags.
- `docker pull ghcr.io/<you>/friday-app:sha-<short-sha>` succeeds and the container's `/health` returns version `1.0.1`.
- Pulling a nonexistent tag fails with `manifest unknown`.
- The package is public.

## Common gotchas

- **Push fails with 403.** The workflow needs `packages: write` permission — the `permissions` block at the top of the pipeline file declares it. Without it, GHCR refuses the push.
- **Pull fails with 401.** GHCR packages start private. Set the package to Public in its settings, or pull while logged in.
- **`manifest unknown`.** The registry has no image with that tag — usually a typo in the tag, or the pipeline has not pushed it yet. Tags are exact.
- **The `sha` field says `dev`.** The build does not pass a `GIT_SHA` build argument yet — Lab 06's final pipeline does. The version is what matters here.

**Next:** [Lab 04 — Environments](Lab-04-Environments)
