# Lab 02 — First Pipeline

Build your first GitHub Actions workflow: every push to your fork runs the tests and builds the Docker image. Nothing deploys yet.

> **Purpose:** watch a pipeline run, and learn to read it — including when it goes red.

| Time | Level | You need first |
| --- | --- | --- |
| About 1 hour | Novice | Lab 01 done (the app runs locally, tests pass, your change is pushed). |

## What it teaches

- What a workflow, a job, a step, and a runner are — and how a workflow file maps to the run you see on GitHub.
- How to read a failed run and find which step broke.
- Why a runner is a fresh machine every time, and why the pipeline installs its own dependencies instead of assuming they are there.

## Full steps

The complete steps live in the repository: [labs/02-first-pipeline/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/02-first-pipeline/README.md). The short version: read `pipeline.yml` in the lab directory, copy it to `.github/workflows/pipeline.yml`, commit and push — the push itself triggers the first run — then watch it in the Actions tab, break a test on purpose to see the run go red, and fix it.

## What success looks like

- The Actions tab shows a run named "Pipeline" with job `test-and-build`.
- The `Run the app tests` step shows 5 passed.
- The `Build the Docker image` step completes without pushing anything — `push: false` means the image is built and then thrown away.
- A deliberate test break turns the run red; reverting it turns it green.

## Common gotchas

- **No run appears.** The workflow file must be in `.github/workflows/` on the branch you pushed, and the push must be to your fork. Check the Actions tab on *your fork*, not the upstream repository.
- **The run fails on the first step.** Read the step log — it shows exactly what ran. Most first failures are YAML indentation errors; validate the file locally with `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/pipeline.yml'))"`.
- **The image build fails.** The build context is the repository root and the Dockerfile is `app/Dockerfile`. If you changed the app layout, the build cannot find its files.

**Next:** [Lab 03 — Images & Registries](Lab-03-Images-and-Registries)
