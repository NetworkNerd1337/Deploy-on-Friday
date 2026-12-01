# Lab 05 — Deploy Strategies

## Objective

Stop deploying by replacing the only copy of the app. Run two copies behind
a reverse proxy, move traffic between them with a health check in front, and
roll back in seconds when the new copy is bad.

## What you will learn

- What a reverse proxy and an upstream are
- Blue-green, canary, and rolling deploys — and when to use each
- How a health gate turns "deploy and pray" into "deploy and prove"
- How to roll back without rebuilding anything

## Prerequisites

- Lab 04 done: you know what staging and production are
- The app at version 1.0.1 (Lab 01) — blue runs 1.0.0, green runs 1.0.1,
  so you can see which copy is serving you

## Concepts

### The reverse proxy

`nginx` sits in front of the app containers and decides which one answers
each request. The app containers are the **upstream**; nginx is the proxy.
Users only ever talk to nginx on port 80 — they never see the app
containers directly. That separation is what makes every strategy in this
lab possible: changing where traffic goes is a one-line change in nginx,
not a redeploy.

### The three strategies

| Strategy | How it works | When to use it |
| --- | --- | --- |
| **Blue-green** | Two identical environments. Blue serves traffic; green gets the new version. Switch traffic all at once, after a health check. | When you want an instant, complete rollback: the old version is still running, untouched. |
| **Canary** | The new version gets a small share of traffic first (here, 10%). Watch it, then grow the share. | When you want real-user evidence before full rollout, and you can tolerate a few users hitting the new version. |
| **Rolling** | Replace containers one at a time: stop one old container, start a new one, health-check it, repeat. | When you have many replicas and want no extra hardware. The old version disappears as the new one arrives, so rollback means redeploying the old version. |

Blue-green is the safest rollback (the old copy is still there). Canary is
the safest rollout (only 10% of users meet a bug). Rolling is the cheapest
(no second environment). This lab does blue-green and canary hands-on; the
rolling pattern is the same health gate applied one container at a time.

### The health gate

Every switch in this lab is gated on `/health`. Before traffic moves to a
new copy, `health-gate.sh` curls that copy's health endpoint until it
answers `ok` — or gives up and refuses. A deploy that fails its health
check never receives traffic. That is the whole trick: the gate, not the
switch, is what makes deploys safe.

## Steps

All commands in this lab run from this directory:

```bash
cd labs/05-deploy-strategies
```

### 1. Read the setup

- `docker-compose.yml` — three services: `blue` (version 1.0.0, port
  8001), `green` (version 1.0.1, port 8002), and `proxy` (nginx, port 80).
  Each app container has a health check, and the proxy waits for both to
  be healthy before it starts.
- `nginx.conf` — the active proxy config. The `upstream app` block names
  the container currently serving traffic. Right now it says `blue`.
- `nginx-canary.conf` — the same proxy, but with traffic split 90/10
  between blue and green.
- `switch.sh`, `rollback.sh`, `health-gate.sh` — the three scripts you will
  use. Read them; each one is under 20 lines.

### 2. Start blue, green, and the proxy

```bash
docker compose up -d --build
```

Check each copy directly:

```bash
curl http://127.0.0.1:8001/health
curl http://127.0.0.1:8002/health
```

Both should answer `ok` — blue with version `1.0.0`, green with `1.0.1`.
Now check the proxy:

```bash
curl http://127.0.0.1:80/health
curl http://127.0.0.1:80/
```

The proxy answers with version `1.0.0`: traffic is going to blue.

### 3. Blue-green switch

Gate green first — never switch to a copy you have not health-checked:

```bash
bash health-gate.sh http://127.0.0.1:8002/health
bash switch.sh green
curl http://127.0.0.1:80/
```

The homepage now shows version `1.0.1`. The switch was a one-line change
in `nginx.conf` plus a reload — no container was rebuilt or restarted, and
the deploy took about a second.

Switch back, the same way:

```bash
bash switch.sh blue
curl http://127.0.0.1:80/
```

Version `1.0.0` again. That round trip is the rollback story for
blue-green: the old copy never stopped running.

### 4. Canary: 10% of traffic to green

Copy the canary config over the active one and restart the proxy:

```bash
cp nginx-canary.conf nginx.conf
docker compose restart proxy
```

Now hit the homepage twenty times and count which version answers:

```bash
for i in $(seq 1 20); do curl -s http://127.0.0.1:80/ | grep -o '1\.0\.[01]'; done | sort | uniq -c
```

Expected output (the exact counts vary — weights are per-request, not exact):

```text
  18 1.0.0
   2 1.0.1
```

Most requests still hit blue; a few hit green. In a real canary you would
watch error rates and latency on that 10% before raising it. When you are
done, restore the blue-green config:

```bash
git checkout nginx.conf
docker compose restart proxy
```

### 5. The rollback drill: a bad green

This is the drill the whole lab is for. Make green unhealthy on purpose.
In `docker-compose.yml`, under the `green` service, add one line to its
`environment` block:

```yaml
      - FORCE_UNHEALTHY=1
```

Rebuild green and run the gate:

```bash
docker compose up -d --build green
bash health-gate.sh http://127.0.0.1:8002/health
```

The gate fails — twelve tries, no healthy answer — and exits non-zero.
Green is broken, and because the gate failed, you do not switch. Traffic
stays on blue, users never notice, and the drill is already a success: the
bad deploy was caught before it served anyone.

Now roll back — which, in blue-green, means confirming you are still on
blue and proving it:

```bash
bash rollback.sh
curl http://127.0.0.1:80/
```

Version `1.0.0`. Then fix green: remove the `FORCE_UNHEALTHY=1` line,
rebuild, and gate it again:

```bash
docker compose up -d --build green
bash health-gate.sh http://127.0.0.1:8002/health
```

The gate passes. Now the switch is safe.

### 6. Tear down

```bash
docker compose down
```

## Expected output

- The proxy serves version `1.0.0` before the switch and `1.0.1` after it
- The canary split shows most requests on blue and a few on green
- The health gate fails against the unhealthy green and the switch does
  not happen
- `rollback.sh` leaves traffic on blue with version `1.0.0`

## Check your work

- [ ] You can explain what the proxy does and what an upstream is
- [ ] You switched traffic blue → green → blue and saw the version change
- [ ] You ran a canary and counted the split
- [ ] The health gate refused the bad green, and the rollback kept users on blue
