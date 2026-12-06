# Capstone: The Friday Deploy

Ship a real feature end to end on a Friday afternoon, the way the whole series has been building toward: branch, pull request, CI, staging, approval, canary, verify, and then a rollback drill, because a deploy without a practiced way back is not finished.

> **Purpose:** prove the whole delivery chain works by using it for real, and prove you can undo it.

| Time | Level | You need first |
| --- | --- | --- |
| 2 to 3 hours | Intermediate | Labs 00 to 06 done: pipeline, registry, environments, strategies, and safety nets all in place on your fork. |

## What it teaches

- How the pieces from Labs 01 to 06 fit together into one delivery.
- How to ship a feature, not just code.
- That a Friday deploy is safe when every step is gated, and reckless when any step is skipped.

## The feature

Add an **About page** to the Friday App: a new `/about` route showing the app version, the build SHA, and one line describing the latest change, plus a test for it, and a version bump to `1.1.0`.

## Full steps

The complete steps live in the repository: [labs/capstone/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/capstone/README.md). The short version: branch `feature/about-page`, implement the route, template, and test, open a pull request, let the pipeline (tests, then Trivy scan) go green, get it approved, merge, watch staging prove it, approve production, canary it through the Lab 05 proxy, verify with `verify.sh`, switch fully; then revert the merge, watch `/about` disappear, and restore it.

## What success looks like

- The pull request is green (tests and scan) and merged with an approval.
- Staging serves `/about` with version `1.1.0`.
- Production approved the same `sha-` tag staging proved.
- The canary split shows both versions; the full switch shows only `1.1.0`.
- `verify.sh` passes against the proxy after the rollout.
- The revert removes `/about`; the re-revert brings it back.

## Common gotchas

- **The pull request cannot merge.** Branch protection requires a green pipeline and one approval. Check the Actions run first, then the approval.
- **Staging does not show the About page.** The deploy workflow builds from `main`, make sure the merge actually landed before the run started.
- **The canary shows only one version.** The green container builds version `1.0.1` by default. Change its build argument to `1.1.0` first, as the capstone README says.
- **The rollback verify "fails".** After the revert, `verify.sh` should fail on `/about`; the page is gone, because the feature is gone. A failed check here is the correct result: it proves the rollback actually removed the feature.

**Next:** [Roadmap](Roadmap)
