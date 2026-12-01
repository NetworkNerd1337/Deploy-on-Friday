# Roadmap

What comes next after v1. Everything here is planned, not done — a public list of what comes next, not a promise of when.

> **Purpose:** where this project goes after the eight labs.

| | Time | Level | You need first |
| --- | --- | --- | --- |
| This page | 2 minutes | — | Nothing |

## Next

- **Kubernetes deploy target** — take the same app and the same pipeline and land it on a local cluster (kind or k3s): Deployments, Services, Ingress, and a rolling update you can watch. Builds directly on Lab 05.
- **Argo CD / GitOps** — the repository becomes the source of truth for what is deployed: a commit to a config repo syncs to the cluster, and a revert is a rollback. Teaches the GitOps pattern real teams use.
- **Feature flags** — ship code to production dark, then turn it on for a percentage of users without a redeploy. Pairs with the canary work in Lab 05 and the capstone.

## Later

- **DORA metrics** — measure the pipeline you built: deployment frequency, lead time for changes, change failure rate, and time to restore service. The four numbers that tell you whether a pipeline is actually good.
- **Terraform for the deploy target** — define the staging and production environments as code, so a new environment is a `terraform apply` away instead of a weekend of clicking.

If you want a lab that is not listed here, open an issue describing who it is for and what the learner can do afterwards that they could not do before. A lab idea needs a learner outcome, not just a topic.

**Next:** [Maintaining This Wiki](Maintaining-This-Wiki)
