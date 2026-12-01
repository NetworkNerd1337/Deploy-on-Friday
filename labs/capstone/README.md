# Capstone — The Friday Deploy

## Objective

Ship a real feature end to end on a Friday afternoon, the way the whole
series has been building toward: branch, pull request, CI, staging,
approval, canary, verify — and then a rollback drill, because a deploy
without a practiced way back is not finished.

## What you will learn

- How the pieces from Labs 01–06 fit together into one delivery
- How to ship a feature, not just code
- That a Friday deploy is safe when every step is gated, and reckless
  when any step is skipped

## Prerequisites

- Labs 00–06 done: pipeline, registry, environments, strategies, and
  safety nets all in place on your fork
- Branch protection on `main` (Lab 06): pull requests, green tests, one
  approval

## The feature

Add an **About page** to the Friday App. It is small, visible, and
testable — a real feature, not a toy:

- A new route, `/about`, that renders a page showing the app version, the
  build SHA, and one line describing the latest change.
- A test asserting that `/about` returns 200 and contains the version.
- A version bump to `1.1.0` — the minor version moves because the app
  gained a feature.

The spec is exact, so you know when you are done:

1. `GET /about` returns 200 and the page contains the current version
   string and the build SHA.
2. `GET /health` is unchanged.
3. `python3 -m pytest app/tests -v` passes, including your new test.
4. The homepage is unchanged.

One line of changelog text is enough — for example, "1.1.0 — added the
About page." Put it on the page itself, so the deploy is visible in the
product, not just in Git.

## Steps

### 1. Branch

```bash
git checkout -b feature/about-page
```

Everything from here happens on this branch. `main` stays deployable the
whole time.

### 2. Implement

Add the route to `app/app.py`, a template `app/templates/about.html`,
and a test in `app/tests/test_app.py` for the new route. Bump the default
version in `app/app.py` from `1.0.1` to `1.1.0`.

Run the tests locally until they pass:

```bash
python3 -m pytest app/tests -v
```

Run the app and check the page yourself:

```bash
python app/app.py
```

Open <http://127.0.0.1:5000/about> and confirm it shows version `1.1.0`
and the changelog line.

### 3. Open a pull request

```bash
git add app/
git commit -m "Add About page and bump version to 1.1.0"
git push -u origin feature/about-page
```

Open the pull request on GitHub. The pipeline runs on the pull request:
tests, then the Trivy scan. Both must be green before the branch can merge
— branch protection enforces it. Ask someone to approve it, or approve it
yourself if you are working alone (branch protection requires one approval;
on your own fork, that approval is yours to give, and the record still
shows it happened).

### 4. Merge and watch staging

Merge the pull request. The merge to `main` starts the deploy workflow:
the image is built once, pushed as `sha-<short-sha>` and `staging`, and
the staging job smoke-tests it.

Check staging on your machine:

```bash
export GHCR_OWNER=$(gh api user --jq .login)
docker compose -f labs/04-environments/docker-compose.staging.yml pull
docker compose -f labs/04-environments/docker-compose.staging.yml up -d
curl http://127.0.0.1:8080/about
docker compose -f labs/04-environments/docker-compose.staging.yml down
```

The About page should answer on staging with version `1.1.0`.

### 5. Approve production

The deploy run now waits at the production approval gate. Review what is
about to deploy — the same `sha-` tag staging just proved — and approve
it. The workflow promotes that image to `stable`.

### 6. Canary, then full rollout

Do not send 100% of traffic to the new version at once. In
`labs/05-deploy-strategies`, build green from the new code (it already
builds version 1.0.1 by default — change the green build argument to
`1.1.0` first), then run the canary:

```bash
cd labs/05-deploy-strategies
docker compose up -d --build
bash health-gate.sh http://127.0.0.1:8002/health
cp nginx-canary.conf nginx.conf
docker compose restart proxy
```

Verify with the script in this directory:

```bash
bash ../capstone/verify.sh http://127.0.0.1:80 1.1.0
```

It checks `/health` and `/about` on the proxy and confirms the version.
Hit the homepage a few times and confirm the canary split shows both
versions, then complete the rollout:

```bash
bash switch.sh green
bash ../capstone/verify.sh http://127.0.0.1:80 1.1.0
```

Version `1.1.0` everywhere, About page live.

### 7. The rollback drill

A deploy is not done until you have proved you can undo it. Revert the
merge:

```bash
git log --oneline -5
git revert -m 1 <merge-commit-sha>
git push
```

The pipeline runs on the revert, staging proves it, you approve
production, and `stable` points at the pre-feature image again. Verify:

```bash
bash labs/capstone/verify.sh http://127.0.0.1:80 1.0.1
```

That command should fail on `/about` — the page is gone, because the
feature is gone. A failed check here is the correct result: it proves the
rollback actually removed the feature. Then run the same script against
the staging URL to confirm staging matches, and write a one-paragraph
postmortem for the drill using the Lab 06 template: what you did, how
long the rollback took, and what you would change.

Finally, restore the feature — the revert was a drill, not a decision:

```bash
git revert <revert-commit-sha>
git push
```

Let it flow through the pipeline again, and verify version `1.1.0` is back
on the proxy. Then tear the lab down:

```bash
cd labs/05-deploy-strategies && docker compose down
```

## Expected output

- The pull request is green (tests and scan) and merged with an approval
- Staging serves `/about` with version `1.1.0`
- Production approved the same `sha-` tag staging proved
- The canary split shows both versions; the full switch shows only `1.1.0`
- `verify.sh` passes against the proxy after the rollout
- The revert removes `/about`; the re-revert brings it back

## Check your work

- [ ] The About page exists, is tested, and shows version `1.1.0`
- [ ] Every gate held: tests, scan, staging, approval, canary
- [ ] You can say which `sha-` tag is live in production right now
- [ ] You rolled the feature back and restored it, on purpose, and can say
      how long each took
