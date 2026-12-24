# Status & handoff

> Read this at the start of every session. **Keep it under one page.** Update it in the same PR as the
> work (no separate status PRs). Technical notes go into [docs/notes/](notes/README.md), finished work
> stays in git, issues and PRs; the old log is in [docs/history.md](history.md).

_Last updated: 2026-12-24_

## Where we are

- **Accepted by the PO:** M1 - M3.5, and (playtest 2026-11-29) M3.6 town look, M3.7 tricks, M5 heroes,
  M4.5 gear, M6 look & feel, spec 04b loadout view, spec 11 evolutions.
- **Not accepted:** M4 night siege; **switched off** (#396, comes back with its own spec).
- **Playtest round 2, done, not yet played:** #394 close X on every overlay menu, #395 new dash badge,
  #396 siege off, #397 catchy run music (new tune, clap, chip lead at 5:00), #398 Comfy Cloud aura +
  comfy wave; #411 evolved looks 1 (Lasso Lash gold rope + loop + snip stars, Bowling Buttons big blue
  buttons that lie on the floor + strike stars, Cat's Cradle thick violet threads that twang).
- `main` is protected (needs **CI passed**); document-only changes skip the game tests.

## Next step

Milestone **Playtest round 2** (order approved by the PO):

1. **#399 evolved weapon visuals** up to Banana Split's level: look board approved 2026-12-04
   (https://claude.ai/artifact/5r9aTztA3XhcsPpnwXwpxc), spec 11 §4.7 (spec PR, PO merges). Build in order:
   ~~#411~~ Lasso / Bowling / Cradle (done), ~~#412~~ Pincushion / Storm / Snow Day, ~~#413~~ Hopscotch / Unzipper /
   Yarn Bomb / Bear Slam (all built; waiting for the PO's playtest, P-45). Comfy Cloud waits for the PO's playtest of #398. Screenshot recipe: scratch
   `extends SceneTree` that starts a run like `tools/benchmark.gd`, removes Banane's weapons, adds one
   evolution, spawns ~70 high-health shamblers 130-430 px away and saves `root.get_texture().get_image()`
   at a few times (windowed console exe, not `--headless`; keep it off the PO's screen: `--position -6000,-6000` and
   `WINDOW_FLAG_NO_FOCUS`).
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
