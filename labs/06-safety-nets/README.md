# Lab 06 — Safety Nets

## Objective

Make the pipeline refuse to ship bad code, make secrets impossible to leak
by accident, and practice the two skills every on-call engineer needs: the
rollback and the postmortem.

## What you will learn

- How secrets work in GitHub Actions, and what never to commit
- How image scanning with Trivy fits into a pipeline
- How branch protection turns good practice into a rule
- How to run a rollback drill and write a blameless postmortem

## Prerequisites

- Lab 05 done: you have switched traffic and rolled back by hand
- Lab 04 done: staging and production environments exist

## Concepts

### Secrets

A **secret** is a credential the pipeline needs but must never show: a
token, a password, a key. GitHub stores secrets encrypted and hands them to
a workflow run as environment variables — masked in the logs, so even the
run's output cannot leak them.

Three rules cover almost everything:

1. **Never commit a secret.** Not in code, not in a config file, not in a
   screenshot in a pull request. If it is in Git history, it is public.
   This repository's `.gitignore` excludes `.env` files for exactly this
   reason.
2. **Use the token GitHub gives you.** Workflows already have
   `GITHUB_TOKEN`, created fresh for each run. Labs 03 and 04 use it to log
   in to GHCR. It expires when the run ends, so there is nothing to rotate
   and nothing to leak.
3. **Real secrets live in repository secrets** (Settings → Secrets and
   variables → Actions), never in workflow files. If a workflow file
   contains a token, anyone who can read the repository can read the token.

### Image scanning

The image you ship contains an operating system and dozens of libraries.
Any of them can have a known vulnerability. **Trivy** scans the image for
known vulnerabilities (CVEs) and reports each one with a severity:
`CRITICAL`, `HIGH`, `MEDIUM`, or `LOW`.

This lab adds a scan step to the pipeline between the build and the push:
the image is built, scanned, and only pushed if no `CRITICAL` or `HIGH`
vulnerability is found. A failing scan blocks the deploy the same way a
failing test does — the bad image never reaches the registry.

A scan finding is not a lab failure. It is the scanner doing its job. When
a scan fails, the fix is usually to update the base image or a dependency,
rebuild, and scan again. The lab shows you what that looks like.

### Branch protection

Branch protection turns "please don't push straight to main" into a rule
GitHub enforces. After this lab, `main` requires:

- Every change arrives by pull request.
- The pipeline's test job passes before merging.
- At least one approval from someone other than the author.
- No force pushes, no deleting the branch.

The point is not bureaucracy. It is that the safety nets stop depending on
everyone remembering to be careful, and start depending on a setting no one
can forget.

### The postmortem

When something breaks in production, the fix is only half the job. The
other half is the **postmortem**: a short, blameless write-up of what
happened, why, and what changes so it does not happen again. Blameless
means the document names systems and decisions, never people. "The deploy
went out without a health gate" is a postmortem finding; "Alex deployed
without checking" is blame, and blame teaches nobody anything.

## Steps

### 1. Read the final pipeline

Open `pipeline.yml` in this directory. It is the Lab 03 pipeline with two
changes:

1. A `scan` job runs after `test`: it builds the image, runs Trivy against
   it, and fails the run on any `CRITICAL` or `HIGH` vulnerability.
2. The `publish` job now needs both `test` and `scan`, and it passes the
   real commit SHA into the image as a build argument, so `/health` shows
   the exact commit a running container was built from.

Install it the same way as before:

```bash
cp labs/06-safety-nets/pipeline.yml .github/workflows/pipeline.yml
git add .github/workflows/pipeline.yml
git commit -m "Lab 06: scan images before publishing"
git push
```

Watch the run. The `scan` job prints a table of what Trivy found. On a
fresh `python:3.12-slim` image it should be short — often empty at
`CRITICAL`/`HIGH`. If it is not empty, read the table: each row names the
package, the installed version, the fixed version, and the CVE. That table
is the whole point of the step.

### 2. Read a scan failure

To see what a failing scan looks like, temporarily lower the bar: in your
copy of `pipeline.yml`, change `severity: CRITICAL,HIGH` to
`severity: CRITICAL,HIGH,MEDIUM,LOW` and push. The scan now fails on
anything Trivy finds at any severity — which, on a real base image, is
usually something. Read the failing table, then revert the change and push
again. The run goes green.

The lesson is where the gate sits: between the build and the push. A
vulnerable image that never reaches the registry cannot be deployed by
anyone, including you on a Friday afternoon.

### 3. Turn on branch protection

In your fork, go to **Settings → Branches → Add branch protection rule**
for `main`:

- Check **Require a pull request before merging**, and set required
  approvals to 1.
- Check **Require status checks to pass before merging**, and select the
  `test` job from the pipeline.
- Check **Block force pushes**.

Save the rule. Now try to push straight to `main`:

```bash
git push origin main
```

GitHub refuses. That refusal is the safety net working. From here on,
every change goes through a pull request, a green pipeline, and an
approval — which is exactly the flow the capstone practices.

### 4. The incident drill

Break production on purpose, then recover it — on the clock, and with the
postmortem afterwards.

1. In `labs/05-deploy-strategies`, switch traffic to green, then make
   green unhealthy the way Lab 05 showed you (`FORCE_UNHEALTHY=1`,
   rebuild). The proxy now serves a green that answers 503.
2. Notice the failure the way a user would: `curl http://127.0.0.1:80/`
   fails. Note the time.
3. Roll back: `bash rollback.sh`. Confirm the homepage answers again with
   version `1.0.0` and note the time.
4. Fix green (remove the environment line, rebuild, health-gate it), then
   switch back when the gate passes.

You just did an incident: detection, rollback, fix, verification.

### 5. Write the postmortem

Copy `postmortem-template.md` in this directory to `postmortem.md` and
replace the example facts with your drill's facts: what happened, when,
what the impact was, and what you will change. The template is a worked
example from the Lab 05 drill — use its shape, not its numbers. Keep it
blameless: name the missing check, not the person. One concrete action is
enough — for example, "make the switch script run the health gate itself,
so a switch without a passing gate is impossible" — if it is a change to
the process, not a promise to be more careful.

`postmortem.md` is gitignored, so it stays on your machine. Real
postmortems are shared with the team; this one is practice.

## Expected output

- The `scan` job is green and its log shows the Trivy table
- A deliberate severity change fails the scan; reverting it passes
- A direct push to `main` is refused by branch protection
- The drill's rollback restores version `1.0.0` on the proxy
- `postmortem.md` exists and names a concrete process change

## Check your work

- [ ] You can explain what Trivy scans and where the gate sits
- [ ] You can say the three secrets rules without looking
- [ ] Branch protection refuses a direct push to `main`
- [ ] Your postmortem names a system fix, not a person
