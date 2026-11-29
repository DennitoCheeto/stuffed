# Status & handoff

> Read this at the start of every session. **Keep it under one page.** Update it in the same PR as the
> work (no separate status PRs). Technical notes go into [docs/notes/](notes/README.md), finished work
> stays in git, issues and PRs; the old log is in [docs/history.md](history.md).

_Last updated: 2026-11-29_

## Where we are

- **Accepted by the PO:** M1, M2, M3, M3.5.
- **Built, playtest pending:** M3.6 town look, M3.7 building tricks, M4 night siege, M5 plushie heroes,
  M4.5 sewn-on gear, M6 look & feel, the Nov 2026 playtest fixes, spec 04b loadout view,
  spec 11 every weapon evolves (last merge: #388).

## Next step

- **The PO plays the "latest" build.** Open questions: P-22 … P-44 (in specs 05-11).
- Proposed by Claude, not decided yet: a limit of one unplayed milestone, and an in-game feedback key
  (would need a small spec).

## Open points

- First playtest round (2026-11-21) is fixed but not re-checked by the PO: two music tracks at once
  (#326: if still heard, ask exactly when), boss slips (#327), Stuffing Cloud strength (#329, tune `area`
  down if too strong, not under ~115), dash display (#330), hit area ring (#339: if still odd, grow
  `hitbox_radius` in the hero `.tres`).
- #172 (hero clarity) stays open until the playtest. #332 and #184 look finished but are still open.
- PO to confirm: the Tricks panel opens with **T** (the spec says E).
- If late-game stutter comes back, profile the PO's exact weapons.
- Tune trick and gear prices after the playtest.

## PO direction

- Features first, polish later; batch playtests.
- Parked: walking into buildings, a night variant of the look. Co-op joining comes with M7.
