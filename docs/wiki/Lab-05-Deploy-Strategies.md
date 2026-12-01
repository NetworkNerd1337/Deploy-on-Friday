# Lab 05 — Deploy Strategies

Stop deploying by replacing the only copy of the app. Run two copies behind a reverse proxy, move traffic between them with a health check in front, and roll back in seconds when the new copy is bad.

> **Purpose:** the switch is easy — the health gate in front of it is what makes deploys safe.

| Time | Level | You need first |
| --- | --- | --- |
| 1–2 hours | Intermediate | Lab 04 done (you know what staging and production are). |

## What it teaches

- What a reverse proxy and an upstream are: users talk to nginx on port 80 and never see the app containers directly.
- Blue-green, canary, and rolling deploys — and when to use each.
- How a health gate turns "deploy and pray" into "deploy and prove".
- How to roll back without rebuilding anything: the old copy is still running.

## The setup

```mermaid
flowchart LR
    classDef app fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef proxy fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You — curl :80]:::you --> PROXY[nginx proxy — port 80]:::proxy
    PROXY --> BLUE[blue — 1.0.0 — port 8001]:::app
    PROXY -.-> GREEN[green — 1.0.1 — port 8002]:::app
```

The solid line is live traffic; the dotted line is the copy waiting for its turn. `switch.sh` moves the solid line. `rollback.sh` moves it back.

## Full steps

The complete steps live in the repository: [labs/05-deploy-strategies/README.md](https://github.com/NetworkNerd1337/Deploy-on-Friday/blob/main/labs/05-deploy-strategies/README.md). The short version: start blue, green, and the proxy; check each copy directly, then through the proxy; switch traffic to green after gating it; run a canary with the 90/10 config and count the split; then run the rollback drill — make green unhealthy, watch the gate refuse it, roll back, and fix green.

## What success looks like

- The proxy serves version `1.0.0` before the switch and `1.0.1` after it.
- The canary split shows most requests on blue and a few on green.
- The health gate fails against the unhealthy green and the switch does not happen.
- `rollback.sh` leaves traffic on blue with version `1.0.0`.

## Common gotchas

- **The proxy serves the wrong version.** Check `nginx.conf`: the `upstream app` block names the container currently serving traffic. `switch.sh` rewrites that line and reloads nginx — if you edited the file by hand, make sure the reload happened.
- **The health gate times out.** The gate curls the copy's own port (8001 for blue, 8002 for green). Check the container is up with `docker compose ps` — and check whether `FORCE_UNHEALTHY=1` is still set from the drill.
- **`nginx -s reload` fails.** The config has an error. Run `docker compose exec proxy nginx -t` to see it.
- **The canary counts are not exactly 90/10.** Weights are per-request, not exact. Over twenty requests you will see roughly the split, not precisely it.
- **Port 80 is already in use.** Another service on your machine owns it. Stop that service before starting the proxy.

**Next:** [Lab 06 — Safety Nets](Lab-06-Safety-Nets)
