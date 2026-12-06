# Reading Order

The core path through Deploy on Friday, in order. The labs build on each other, skipping ahead works, but you will miss the part where the pieces connect.

> **Purpose:** the one path to follow from zero to the capstone, with a checkpoint at each step so you know when to move on.

| | Time | Level | You need first |
| --- | --- | --- | --- |
| This page | 2 minutes | none | Nothing |

Times are rough guides, not deadlines. Take as long as you need.

## The core path

| Step | Page | Rough time | Checkpoint, move on when… |
| --- | --- | --- | --- |
| 1 | [The Reference App](The-Reference-App) | 15 minutes | You can say what the two endpoints do and what "healthy" looks like. |
| 2 | [Lab 00: Setup](Lab-00-Setup) | About 30 minutes | `bash labs/00-setup/check-env.sh` ends with `0 failed`. |
| 3 | [Lab 01: The App](Lab-01-The-App) | About 1 hour | The homepage shows your tagline and version `1.0.1`, and all 5 tests pass. |
| 4 | [Lab 02: First Pipeline](Lab-02-First-Pipeline) | About 1 hour | A Pipeline run is green on your fork, and you have seen one go red and fixed it. |
| 5 | [Lab 03: Images & Registries](Lab-03-Images-and-Registries) | About 1 hour | You pulled a `sha-` tag from GHCR and ran it locally. |
| 6 | [Lab 04: Environments](Lab-04-Environments) | 1 to 2 hours | Production only received the `sha-` tag staging proved, after your approval. |
| 7 | [Lab 05: Deploy Strategies](Lab-05-Deploy-Strategies) | 1 to 2 hours | The health gate refused the bad green, and the rollback kept users on blue. |
| 8 | [Lab 06: Safety Nets](Lab-06-Safety-Nets) | 1 to 2 hours | A direct push to `main` is refused, and your postmortem names a process fix. |
| 9 | [Capstone](Capstone) | 2 to 3 hours | Version `1.1.0` is live with the About page, and you rolled it back and restored it on purpose. |

## If you only have an evening

Do steps 1 to 4: understand the app, get your machine ready, change it and test it, and watch your first pipeline go green. That is a complete, satisfying evening, and everything after it delivers the same app, leave the pipeline in place.

## Lookup pages

Not part of the path, use these when you need them:

- [Contents](Contents): every page in the wiki, grouped by theme.
- [Glossary](Glossary): pipeline, registry, canary, and the rest, in plain language.
- [Troubleshooting](Troubleshooting): real failure modes and what to try.
- [Roadmap](Roadmap): what comes next after v1.

**Next:** [The Reference App](The-Reference-App)
