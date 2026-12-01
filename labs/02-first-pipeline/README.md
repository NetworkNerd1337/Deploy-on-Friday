# Lab 02 — First Pipeline

## Objective

Build your first GitHub Actions workflow: every push to your fork runs the
tests and builds the Docker image. Nothing deploys yet — the point is to
watch a pipeline run and learn what each part does.

## What you will learn

- What a workflow, a job, a step, and a runner are
- How a workflow file maps to the run you see on GitHub
- How to read a failed run and find which step broke

## Prerequisites

- Lab 01 done: the app runs locally, tests pass, your change is pushed
- A fork of this repository (Lab 00) — the workflow runs on your fork

## What a pipeline is

A pipeline is a list of steps that runs automatically when something
happens — here, when you push. GitHub Actions runs it on a fresh virtual
machine called a **runner**, which GitHub provides for free on public
repositories. The pipeline is defined in a YAML file under
`.github/workflows/`. Each file is one workflow; each workflow has jobs;
each job has steps; each step is one command or one reusable **action**.

This lab's pipeline has one job with five steps:

1. Check out your code onto the runner.
2. Set up Python 3.12.
3. Install the dependencies and run the tests.
4. Set up Docker Buildx (the tool that builds images on the runner).
5. Build the Docker image — but do not push it anywhere yet.

The file that defines it is `pipeline.yml` in this directory. Read it before
you copy it: every line is commented, and the lab explains each step below.

## Steps

### 1. Read the pipeline file

Open `pipeline.yml` in this directory. The structure is:

```yaml
name: Pipeline
on: [push, pull_request]
jobs:
  test-and-build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      ...
```

- `name` is what the run is called on GitHub.
- `on` says when it runs: on every push and every pull request.
- `runs-on: ubuntu-latest` picks the runner: a fresh Ubuntu machine.
- `uses:` runs a published action; `run:` runs a shell command.

The action versions are pinned to major versions (`@v7`, `@v4`) that exist
today. Pinning means a new release of the action cannot silently change
what your pipeline does.

### 2. Install the pipeline into your fork

Copy the file into your fork's workflows directory:

```bash
cp labs/02-first-pipeline/pipeline.yml .github/workflows/pipeline.yml
git add .github/workflows/pipeline.yml
git commit -m "Lab 02: first pipeline — test and build"
git push
```

The push itself triggers the first run.

### 3. Watch it run

Open your fork on GitHub, click the **Actions** tab, and open the run named
"Pipeline". You will see one job, `test-and-build`, with its steps. The
steps run in order; a green check means the step passed.

Click into the `Run the app tests` step. You should see the same 5 tests
you ran locally in Lab 01, passing on the runner. Then look at the
`Build the Docker image` step: it builds the image from `app/Dockerfile`
and stops there, because `push: false` — the image is built and then thrown
away. Lab 03 is where it goes somewhere.

### 4. Break it on purpose, then fix it

A pipeline you have never seen fail is a pipeline you do not trust. Break
one test and watch the run go red:

In `app/tests/test_app.py`, change one assertion — for example, in
`test_health_returns_ok_json`, change `"status": "ok"` to
`"status": "broken"`. Commit and push.

The Actions run goes red, and the `Run the app tests` step shows the
failing assertion. That is the pipeline doing its job: it caught the break
before anything shipped.

Now revert the change, commit, and push again. The run goes green.

### 5. Read the run, not just the color

Open the green run and click through the steps once more. Notice:

- The runner is a fresh machine every time — nothing from the previous run
  survives. That is why the pipeline installs dependencies itself instead of
  assuming they are there.
- Each step's logs show exactly what ran. When a step fails, the log is
  where you look first.

## Expected output

- The Actions tab shows a run named "Pipeline" with job `test-and-build`
- The `Run the app tests` step shows 5 passed
- The `Build the Docker image` step completes without pushing anything
- A deliberate test break turns the run red; reverting it turns it green

## Check your work

- [ ] `.github/workflows/pipeline.yml` exists in your fork
- [ ] A run of the Pipeline workflow is green on your fork
- [ ] You can say what a runner, a job, and a step are
- [ ] You broke a test, saw the run go red, and fixed it
