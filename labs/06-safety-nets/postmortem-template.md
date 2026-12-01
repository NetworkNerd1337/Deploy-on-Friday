# Postmortem — Green deploy failed its health check, traffic stayed on blue

Worked example for the Lab 06 incident drill. Copy this file to
`postmortem.md` and replace the facts below with your own drill's facts —
the times, the versions, and the action items. Keep it blameless: name
systems and decisions, never people.

## Summary

A deploy of version 1.0.1 to green failed its health check, so the health
gate refused the traffic switch and users stayed on blue (version 1.0.0).
No user ever saw the broken version.

## Timeline

Times are from the drill, in local time.

- 14:02 — Green rebuilt with `FORCE_UNHEALTHY=1` to simulate a bad deploy.
- 14:03 — `health-gate.sh` run against green's health endpoint; failed
  twelve times, exited non-zero.
- 14:04 — Switch deliberately not run. Rollback script run instead;
  confirmed the proxy was still serving blue.
- 14:05 — Homepage checked: version 1.0.0, healthy.
- 14:07 — `FORCE_UNHEALTHY=1` removed, green rebuilt.
- 14:08 — Health gate passed; switch to green run; homepage showed
  version 1.0.1.

## Impact

No impact. The bad deploy never received traffic, so no user saw an error.
If the gate had not existed, every user would have hit a 503 from the
moment of the switch until someone noticed and rolled back.

## Root cause

The deploy itself was fine as a process — the failure was simulated, not
accidental. The reason the incident had no impact is the health gate: the
pipeline of record (switch only after a passing gate) held. The chain that
matters is what would have happened without it: a bad container would have
received 100% of traffic on the first switch, with detection depending on
someone noticing the errors.

## What went well

- The health gate caught the bad deploy before it served anyone.
- Blue was still running, so rollback was a one-line proxy change, not a
  rebuild.
- Detection was immediate: the gate failed loudly instead of silently.

## What went badly

- Nothing in the drill paged anyone. In a real incident, detection would
  depend on someone watching the deploy or a user reporting it.
- The drill relied on a person remembering to run the gate. Nothing in the
  setup enforces it.

## Action items

Concrete changes, each with an owner. A good action item changes a system
or a process — a checklist, a gate, a default — not a promise to be more
careful.

- [ ] Make the switch script run the health gate itself, so a switch
  without a passing gate is impossible — owner: the engineer who ran the
  drill.
- [ ] Add a deploy checklist to the repository runbook with the gate as a
  required step — owner: the engineer who ran the drill.
