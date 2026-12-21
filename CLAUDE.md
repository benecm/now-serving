# Now Serving: 1,000,000

A short (≈4 h), cheap (2.99 EUR) comedy incremental game for Steam. You hold ticket
No. 1,000,000 in the world's slowest government office; the counter says "Now Serving: 1".
Close the gap by any absurd means necessary. One playthrough, one punchline ending.

- Design doc (source of truth for game design): `docs/DESIGN.md`
- Roadmap and phases: `docs/ROADMAP.md`
- Setup and tooling: `docs/SETUP.md`

If something in this file conflicts with the design doc, the design doc wins for gameplay,
this file wins for code and process. If both are silent, ask.

## Tech stack

- Godot 4 (latest stable 4.x, standard build, NOT .NET). Language: GDScript only.
- 2D only. Side-view, cut-away building. Camera zooms out as floors are added.
- Tests: gdUnit4 (addon in `addons/gdUnit4`), run headless from the command line.
- Steam: GodotSteam GDExtension (added in Phase 7, not before).
- GitHub issues are the task list. `gh` CLI is installed and authenticated.

## Commands

```bash
godot --path . --editor                 # open the editor
godot --path .                          # run the game
godot --path . --headless --quit        # import check / parse errors
addons/gdUnit4/runtest.sh -a res://tests  # run all tests (Windows: runtest.cmd)
```

This machine (Windows, Godot 4.7.2 via winget): `godot` is not on PATH — use the console exe
path from `.mcp.json` (`GODOT_PATH`). `runtest.cmd` needs `GODOT_BIN=<godot exe>` or
`--godot_binary <godot exe>`. After a fresh clone — or after adding any new `class_name`
script — run a headless editor pass (`--headless --editor --quit`) so global classes are
registered; without it the test scripts fail to parse. CI has no display, so it cannot use
`runtest.sh`; it calls `GdUnitCmdTool` directly with `--headless --ignoreHeadlessMode`
(see `.github/workflows/ci.yml`).

If a command here is wrong for this machine, fix this section in the same PR.

## Project layout

```
res://
  autoload/        # singletons: GameState, Economy, EventBus, SaveSystem, Audio
  data/            # ALL game content as .tres resources (upgrades, events, NPCs, gossip)
  resources/       # Resource class scripts (UpgradeData.gd, EventData.gd, NpcData.gd...)
  scenes/
    main/          # Main.tscn, HUD, camera
    floors/        # one scene per department floor
    npcs/          # NPC scenes + behaviour scripts
    ui/            # clipboard panel, flap display, bubbles, menus
    minigames/     # form filling, stamp chains, final duel
  art/             # placeholder and final art (art/placeholder/ is disposable)
  audio/
  tests/           # gdUnit4 tests, mirrors the folders above
tools/             # non-shipping scripts: balance simulator, data validators
docs/
```

## Architecture rules

1. **Content is data.** Upgrades, events, NPC lines, gossip, department unlocks and all
   balance numbers live in `res://data/*.tres`. Code never hard-codes a cost, multiplier,
   duration or line of dialogue. Adding the 70th upgrade must not require a code change.
2. **One source of truth for numbers.** `Economy` (autoload) owns Patience, Forms, Stamps,
   Favours, Influence, Now Serving and NPS. Everything else reads from it or emits requests.
3. **Talk through signals.** Cross-system communication goes through `EventBus` signals.
   No reaching into other nodes with long `get_node()` paths.
4. **Simulation is separate from presentation.** Economy and progression logic must run
   headless with no scene tree, so tests and the balance simulator can drive it.
5. **Save everything that matters** through `SaveSystem` (versioned JSON in `user://`).
   Bump the save version and add a migration when the format changes.
6. **Feel knobs are exposed.** Anything about game feel (shake strength, pop size, flap speed,
   bubble timing, walk speed) is an exported variable or data value, never a magic number,
   so the human can tune it in the inspector without code.
7. **Debug panel.** Keep `F1` debug panel working: game speed multiplier, add currency,
   jump to Now Serving N, trigger any event, unlock any department.

## GDScript conventions

- Static typing everywhere (`var x: int`, typed arrays, typed function signatures).
- `class_name` for Resource classes and reusable components.
- snake_case for files, functions, variables; PascalCase for classes and scenes.
- Big numbers: use `float` for currencies; format for display with the shared
  `NumberFormat.gd` helper only.
- Keep scripts under ~300 lines; split by responsibility, not by habit.
- No new addons or plugins without an issue labeled `hitl` approving it.

## Testing

- Every economy, progression, save or data-validation change gets a gdUnit4 test.
- Visual/feel work is not unit tested; instead, describe in the PR how to see it in-game
  (which debug panel buttons to press).
- `tools/balance_sim.gd` simulates a greedy player and prints time-to-milestone. Any change
  to `data/` balance values must include the simulator output in the PR description and stay
  within the pacing targets in `docs/DESIGN.md` (about 4 h to credits).
- Run the full test suite before opening a PR. Never open a PR with failing tests.

## Workflow: issues, branches, PRs

- Work only from GitHub issues. One issue = one branch = one PR.
- Branch name: `issue-<number>-<short-slug>`. Never commit to `main` directly.
- Commit style: Conventional Commits (`feat:`, `fix:`, `chore:`, `test:`, `docs:`).
- PR description: what changed, how to see it in-game, test results, `Closes #<n>`.
- Labels:
  - `afk` — agent can complete it alone (logic, systems, tests, tooling, data wiring).
  - `hitl` — needs the human: art, sound, game feel, humour/writing approval, balance taste,
    anything subjective. For `hitl` issues: build the plumbing, use clearly marked placeholders,
    expose the knobs, then STOP and ask for a decision in the issue. Don't guess at taste.
  - `phase-N` — roadmap phase; `bug`, `content`, `tech-debt` as needed.
- If an issue is unclear or too big, comment on it with questions or a proposed split
  instead of improvising scope.
- Pick the next issue as: lowest phase first, unblocked, `afk`, oldest first.

## Human decides (never decide these alone)

Art style details, character looks, animation timing feel, sounds and music, jokes and
dialogue tone, final balance numbers, pricing, store page text, anything shown to players
for the first time. Propose options; the human picks.

## Things to avoid

- Over-engineering: no ECS frameworks, no plugin systems, no abstractions with one user.
- Prestige/reset mechanics (explicit design decision: one continuous playthrough).
- Touching `art/` or `audio/` final assets without a `hitl` issue saying so.
- Deleting or rewriting `docs/DESIGN.md` sections; propose changes in an issue instead.
