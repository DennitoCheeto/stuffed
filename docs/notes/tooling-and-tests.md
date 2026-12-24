# Tooling, CI and tests

- Local Godot lives outside the repo: `C:\Users\denhu\Tools\Godot\` (use the `_console.exe` for headless runs).
- No Python on the dev PC, but gdformat/gdlint can run locally from a portable Python (2026-11-19): download
  the python.org 3.12 "embeddable" zip into a scratch folder, enable `import site` in `python312._pth`, run
  `get-pip.py`, then `python.exe -m pip install gdtoolkit==4.5.0` (CI's version) and use `Scripts/gdformat.exe --diff`.
  Enums want one blank line between them. Keep lines ≤ 100 chars (tabs count as 4) and gdformat
  style. gdlint also rejects loading the same file twice in one script (`duplicated-load`): use one `preload` const.
- Watch the screen without a monitor: a scratch `extends SceneTree` script run with
  `-s <script> --write-movie out.png --fixed-fps 60` (call `FeltAtlas.bake(root)` first) writes PNG frames.
- gdlint `class-definitions-order`: signals, consts, plain vars, then `@onready` vars, and all consts at the top of
  test files too. gdformat joins a call or dictionary onto one line whenever it fits in 100 chars.
- Godot on Linux CI often hangs at exit after all tests ran (most runs since M2-12, even docs-only PRs).
  `tools/test.sh` handles it (PR #65): 30 s after `junit.xml` is written it stops Godot and judges the run by
  the report ("Godot did not quit ... stopping it" in the log is fine). A hang *during* the tests still hits the
  20-min job timeout: then look for a real cause. Timing asserts in scenarios: allow one frame (PR #64).
- CI checks can show "pending" forever after all steps finished (GitHub glitch): re-run that job
  (`gh run rerun <run> --job <job>`), don't merge on pending.
- Pausing: the run **freezes itself** (`Run.freeze(reason)`, process mode disabled) instead of `get_tree().paused`,
  because GUT's waiting helpers stop when the tree is paused. Menus that must work while frozen use process mode
  "always".
- Tests on Linux CI: never `watch_signals` / keep references to objects that free themselves (peels, runs) — it
  segfaulted once. Connect a lambda that records into an array instead.
- Headless has no mouse position: `PlayerInput` remembers mouse-motion events. Tests convert world → canvas →
  window coordinates (`get_canvas_transform()`, then `get_screen_transform()`) before sending mouse motion.
- Don't touch DisplayServer/Input (e.g. the cursor) in `_exit_tree` of long-lived nodes: the Linux test run hung
  at exit once (PR #29). CI tests run as 4 parallel jobs (2026-11-22, one job had reached 30 min): Typecheck, Unit tests,
  Scenario tests 00-04, Scenario tests 05+ (`tools/test.sh --shard=unit|scenarios-1|scenarios-2`; the shard
  writes its own `test-results/shard.gutconfig.json`), 25 min timeout each. New scenario files go to shard 2:
  if it outgrows shard 1, move the split in `tools/test.sh`.
- GUT `wait_physics_frames(1)` in a loop is not exactly one frame per call: measure time with `run.elapsed`.
- Scenario tests write the run log to `user://test_run_log.jsonl`, never the real `run_log.jsonl`.
  M2 log fields: `evolutions` (name, time, player), `rerolls_used`/`skips_used`/`banishes_used` (from
  `CardControls.*_used`, a dev refill doesn't reset them), `mini_boss_defeated_at`/`boss_defeated_at` (null = not beaten).
- `docs/` has a `.gdignore`; shell scripts need the executable bit in git (`git update-index --chmod=+x`).
- Optional later: `@claude` GitHub workflow (as in Tastey) needs the `CLAUDE_CODE_OAUTH_TOKEN` repo secret.
- gdformat wants exactly one newline at the end of a file. Bash heredocs containing apostrophes broke in this
  tool twice: write files with the Write tool instead.
- gdformat joins a function signature onto one line when it fits in 100 chars (tabs = 4), and splits inline
  lambdas in calls onto their own lines: in tests prefer small wait helpers over `func() -> bool:` arguments.
  Avoid `\"` escapes in strings (it rewrote one).
- Local only: `test_03_town_flow` "Esc in town" and `test_03_scrapbook` "Esc closes it" fail when run alone on the
  dev PC (pass in the full run and CI).
- Benchmark (`tools/benchmark.gd`) now walks title → fort → Bedroom and uses its own save/settings files.
  Absolute fps from Claude's sessions on the PO's PC are low (~9 fps on `main` too, 2026-10-25): compare
  branch vs `main` and draw calls, not against old numbers. Outlined `draw_rect` on every wall block added ~250
  draw calls: keep repeated small shapes plain or bake them.
- Script cycles (M5-08): CI's typecheck (`tools/check.sh`) fails with "N resources still in use at exit" when a
  new class reference closes a loop of scripts (here `ScrapbookRules` → `HeroRoster`, and `WeaponColumn` →
  `HeroRoster`). Tests still pass, so check locally: `<godot_console> --headless --path . --check-only --script
  res://src/arena/arena.gd` must print no ERROR. Fix: look the roster up from a UI/runtime script
  (`ScrapbookBook.note_of`) or copy what is needed into the data (`RunResult.hero_names`).
- Parallel worktrees (like the former `Game-m6`) share the same `user://` folder (same project name): two test runs at
  the same time overwrite each other's `test_save.json` etc. and save tests fail at random. Run local tests only
  while no other Godot is running (`tasklist | grep -i godot`); CI is unaffected.
- Local only: `test_04_menu_look` "Esc opens the pause menu" fails when that file runs alone (also on `main`).
- Typecheck "resources still in use" traps (M4.5-04, CI `tools/check.sh` checks every script as the entry; locally
  run an `--import` first, results without it are unreliable): (1) a static function that calls static functions
  defined **further down** in the same file leaked `TownSave`/`RunHaul`/`TownGear` (`GearBook`): add new static
  helpers below the ones they call. (2) A `SewnButton` subclass holding both a `GearDef` and a `GearRules` leaks
  `FeltDraw`/`StyleBoxFelt` (also on `main`): `GearTile` is a pure view that gets its numbers and texts from
  `SewingTable`. Bisect with leave-one-out scratch scripts in `src/zz_tmp/` (delete them afterwards).
- Never `git checkout <file>` to undo a deliberate test break while the branch has uncommitted work in that
  file: break and restore with the Edit tool.
- Typecheck trap (M4.5-05): a unit test calling `HeroRoster.current()` next to a preloaded `gear_rules.tres`
  leaked resources at exit; tests preload `res://data/heroes/hero_roster.tres` as a const instead.
- Playtest fixes (2026-11-21): merge PRs with `gh pr merge <n> --squash` only (adding `--delete-branch`
  was blocked by the permission check). `Zombie.stun` ignores bosses mid-pattern / in `stun_guard_left`:
  tests that stun a boss twice reset `stun_guard_left`. Music "silence" = `play_track(MusicPlayer.SILENCE)`;
  `audible_decks()` for tests. A headless run with Stuffing Cloud levels up on its kills: disable
  `run.pickups` processing in probes. Look checks of a whole run: scratch `extends SceneTree` that sets
  `SaveStore.path` / `GameSettings.path` first (like `tools/benchmark.gd`) so the real save stays untouched.
- CI and branch protection (2026-11-29): `main` requires the one check **CI passed** (admins too), so add
  new CI jobs to that job's `needs`. The "What changed" job skips tests and build when only `docs/` or
  top-level / `.github` markdown changed. Don't require the matrix job names: a skipped matrix never reports
  them.
- Scenario input is flushed as it is sent (`sender.set_auto_flush_input(true)` in `run_scenario.gd`). Buffered
  events only arrive with the next rendered frame; after a slow frame up to 8 physics frames share one, so a
  `tap_action` could be over before `_unhandled_input` saw it (flaky "the town menu is open" on CI,
  2026-12-24). A scenario making its own `GutInputSender` needs the same line.
