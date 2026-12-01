# Contributing

How to fix a page or a lab.

> **Purpose:** the fastest contribution is a good issue — you do not need to write code to be useful here.

| Time | Level | You need first |
| --- | --- | --- |
| 5 minutes | Novice | Nothing |

## Reporting a mistake

Something wrong, a command that failed, a confusing explanation, or a topic you wish was here? Open an issue on GitHub and include:

1. Which lab and which step (for example, "Lab 03, step 4").
2. The exact command you ran and the exact error you got — copy and paste, do not paraphrase.
3. Your environment: OS, Docker version (`docker --version`), Python version (`python3 --version`), and whether you are on a fork or a clone.

Before opening an issue, check that you are in the project virtual environment, if the lab uses one, and that Docker is running (`docker info`).

Never paste credentials, tokens, private keys, account names, real public IP addresses, or real hostnames into an issue. The labs use only local addresses (`localhost`, `127.0.0.1`) and the public GHCR image names from the labs — keep it that way. Security problems go to the repository owner privately, not through a public issue.

## Contributing a fix or a lab

1. Fork the repository and create a branch for your change (`git checkout -b fix/lab-03-typo`).
2. Keep changes small and focused — one lab, one idea per pull request.
3. Every script must run. Before opening a pull request, run:
   - `python3 -m py_compile` on every Python file you touched.
   - `python3 -m pytest app/tests -v` — the app tests must pass.
   - The lab itself, end to end, on your own fork.
4. Every file a lab README references must exist at the path the README states.
5. No placeholder text, no fake outputs. If a step cannot be tested, say so in the README and mark which output comes from documentation rather than a live run.
6. Match the style of the lab you are editing: plain language, working code first, explanation second.

## Fixing a wiki page

Do not edit pages in the GitHub wiki editor — the next publish overwrites them. Edit the file in `docs/wiki/` and open a pull request instead. See [Maintaining This Wiki](Maintaining-This-Wiki) for the page rules.

**Next:** [Roadmap](Roadmap)
