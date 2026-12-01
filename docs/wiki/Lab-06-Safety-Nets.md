# Lab 06 — Safety Nets

Make the pipeline refuse to ship bad code, make secrets impossible to leak by accident, and practice the two skills every on-call engineer needs: the rollback and the postmortem.

> **Purpose:** safety nets stop depending on everyone remembering to be careful, and start depending on settings no one can forget.

| Time | Level | You need first |
| --- | --- | --- |
| 1–2 hours | Intermediate | Lab 05 done (you have switched traffic and rolled back by hand). |

## What it teaches

- The three secrets rules: never commit a secret, use the token GitHub gives you (`GITHUB_TOKEN`), and keep real secrets in repository secrets — never in workflow files.
- How image scanning with Trivy fits into a pipeline: build, scan, and only push if no `CRITICAL` or `HIGH` vulnerability is found.
- How branch protection turns good practice into a rule GitHub enforces.
- How to write a blameless postmortem: name systems and decisions, never people.

## Full steps

The complete steps live in the repository: [labs/06-safety-nets/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/06-safety-nets/README.md). The short version: install the final pipeline (it adds a Trivy scan job between the build and the push), read a scan failure by temporarily lowering the severity bar, turn on branch protection for `main`, run the incident drill from Lab 05, and write the postmortem from the template in the lab directory.

## What success looks like

- The `scan` job is green and its log shows the Trivy table.
- A deliberate severity change fails the scan; reverting it passes.
- A direct push to `main` is refused by branch protection.
- The drill's rollback restores version `1.0.0` on the proxy.
- Your postmortem names a concrete process change.

## Common gotchas

- **The scan fails.** That is a finding, not a lab failure. Read the table: each row names the package, the installed version, the fixed version, and the CVE. The fix is usually to update the base image or a dependency, rebuild, and scan again.
- **The scan cannot find the image.** The scan job builds with `load: true` so the image exists on the runner. If the build step changes, the scan has nothing to scan.
- **Branch protection does not refuse your push.** Check the rule targets `main`, requires the `test` status check, and blocks force pushes — and push to `main` directly, not to a branch.
- **A secret in a workflow file.** If you ever paste a token into a workflow file, rotate it immediately: anyone who can read the repository can read the token, including from Git history after you delete it.

**Next:** [Capstone](Capstone)
