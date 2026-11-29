# Status & handoff

> Read this at the start of every session. **Keep it under one page.** Update it in the same PR as the
> work (no separate status PRs). Technical notes go into [docs/notes/](notes/README.md), finished work
> stays in git, issues and PRs; the old log is in [docs/history.md](history.md).

_Last updated: 2026-11-29_

## Where we are

- **Accepted by the PO:** M1 - M3.5, and (playtest 2026-11-29) M3.6 town look, M3.7 tricks, M5 heroes,
  M4.5 gear, M6 look & feel, spec 04b loadout view, spec 11 evolutions.
- **Not accepted:** M4 night siege; being switched off (see below).
- **Playtest round 2, done, not yet played:** #394 close X on every overlay menu, #395 new dash badge.
- `main` is protected (needs **CI passed**); document-only changes skip the game tests.

## Next step

Milestone **Playtest round 2** (order approved by the PO):

1. **#396 switch the night siege off** (off, not deleted). Spec change = PR #406 (spec 07 §0, AC-130/131):
   **wait for the PO to merge it**, then implement. The switch goes into `siege_rules.tres`; look at
   `Main` (start_run, show_end, load_town, _end_siege news), `Town` (calendar, dusk, door, warnings),
   `TownHints` / `RunHints`, the town dev menu, `TownBonuses` ("Bedroom only") and the hero picker hint
   (`wardrobe_rules.tres`). Siege tests keep running with the switch on. Read
   [notes/siege.md](notes/siege.md). `run.gd` was tidied for this (#404, 929 lines).
2. #397 a catchier music loop, #398 a real aura for the evolved Stuffing Cloud (small spec change).
3. #399 evolved weapon visuals up to Banana Split's level.
- Later: #400 balance (Böbö very slow) after more play.

## Open points

- PO feedback: bosses still slip "sometimes" (fine for now).
- Confirmed fine: music after the King, hit area ring, Stuffing Cloud length. P-40 (a new player gets
  through alone) happens later.
- PO (2026-11-29): **no limit on unplayed milestones for now**. Proposed, not decided: an in-game
  feedback key.
- PO to confirm: the Tricks panel opens with **T** (the spec says E); tricks are "good, keep them".

## PO direction

- Features first, polish later; batch playtests.
- Parked: walking into buildings, a night variant of the look. Co-op joining comes with M7.
