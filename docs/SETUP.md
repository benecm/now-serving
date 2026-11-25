# Setup guide

Everything needed to go from an empty folder to Claude Code working through GitHub issues.
Do the steps in order. Commands are for macOS/Linux; Windows notes where they differ.

## 1. Install the basics

| Tool | Why | Check |
| --- | --- | --- |
| Godot 4, latest stable 4.x (standard, not .NET) | The engine | `godot --version` |
| Git | Version control | `git --version` |
| GitHub CLI (`gh`) | Skills create issues and PRs through it | `gh auth status` |
| Node.js 18+ | Runs the Godot MCP server and plugin hooks | `node --version` |
| Claude Code (recent version) | The agent | `claude --version` |

- Put `godot` on your PATH (or note its full path; you need it for the MCP server).
  - macOS: `/Applications/Godot.app/Contents/MacOS/Godot`
  - Windows: the full path to `Godot_v4.x-stable_win64.exe`
- Run `gh auth login` once.
- Ultracode needs Claude Code v2.1.203 or newer: run `claude update` if unsure.

## 2. Create the repo and the Godot project

```bash
mkdir now-serving && cd now-serving
git init
# Create a new Godot project in this folder from the Godot project manager (2D, Compatibility
# or Forward+ renderer; Compatibility is lighter and fine for a 2D game).
# Then copy in this kit:
#   CLAUDE.md                -> repo root
#   docs/SETUP.md, docs/ROADMAP.md
#   docs/DESIGN.md           -> export the design doc as Markdown and save it here
#   .mcp.json, .claude/settings.json, .gitignore (from this kit)
gh repo create now-serving --private --source=. --push
```

## 3. MCP servers

### Godot MCP (required)

Lets Claude run the game headless, read the debug output and errors, inspect project
structure and create scenes, instead of guessing from files.

```bash
claude mcp add godot --scope project -e GODOT_PATH=/path/to/godot -- npx @coding-solo/godot-mcp
```

`--scope project` writes `.mcp.json` into the repo (a ready one is in this kit; edit the path).
Start `claude` from the repo root so it picks the file up. Restart Claude Code after adding.

Alternatives exist with more editor tools (scene tree editing, screenshots), some paid. Start
with this one; switch only if you hit a wall.

### GitHub

No MCP needed. The skills below use the `gh` CLI, which is simpler and already authenticated.

## 4. Plugins and skills

Install inside a Claude Code session. Send each command as a separate message.

```text
/plugin install mattpocock-skills@claude-plugins-official
/plugin install superpowers@claude-plugins-official
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

If the official-marketplace names change, the fallbacks are:
`/plugin marketplace add obra/superpowers-marketplace` then
`/plugin install superpowers@superpowers-marketplace`, and `npx skills add mattpocock/skills`.

Then run once: `/setup-matt-pocock-skills` and tell it: issue tracker = GitHub (this repo),
labels = `afk`, `hitl`, `phase-0` … `phase-8`, `bug`, `content`, `tech-debt`.

### Who does what (so the plugins don't fight)

| Job | Use | Notes |
| --- | --- | --- |
| Think a phase through, surface decisions | `/grill-me` (or `/grill-with-docs` once code exists) | You answer; it doesn't build anything |
| Turn the grilled phase into a spec | `/to-prd` | Publishes a PRD as a GitHub issue |
| Split the spec into tasks | `/to-issues` | Vertical-slice issues, marked `afk` / `hitl`, with blockers |
| Implement one issue | superpowers (TDD, debugging, subagent-driven development) | Tell it the plan is the issue; skip its own brainstorm |
| Keep code small | ponytail (always on) | `/ponytail-review` before merging bigger PRs |
| Many independent `afk` issues at once | ultracode workflow | Costs much more usage; use per phase, not per task |

## 5. Claude Code settings

`.claude/settings.json` (in this kit) pre-approves safe commands (git, gh issues/PRs, Godot,
tests) and blocks force-push and pushes to `main`. Review it before using it.

Ultracode / dynamic workflows:

- One task: put the word `ultracode` in your prompt.
- Whole session: `/effort ultracode` or start with `claude --effort ultracode`.
- Pro plan: enable workflows in `/config` first. The first workflow run shows a preview and asks
  you to confirm. Workflows use meaningfully more usage than a normal session.

## 6. Godot addons

| Addon | When | How |
| --- | --- | --- |
| gdUnit4 | Phase 0 | Godot AssetLib → search "gdUnit4" → install → enable in Project Settings › Plugins |
| GodotSteam GDExtension 4.4+ | Phase 7 | AssetLib → "GodotSteam GDExtension 4.4+"; match it to your exact Godot version |

## 7. GitHub project setup (Claude can do this in Phase 0)

- Labels: `afk`, `hitl`, `phase-0` … `phase-8`, `bug`, `content`, `tech-debt`.
- Milestones: one per phase.
- A Project board with columns: Backlog · Ready · In progress · Needs human · Review · Done.
- Branch protection on `main`: PR required.
- GitHub Actions: headless Godot import + gdUnit4 tests on every PR.

## 8. The daily loop

**Start of a phase (you, ~30–60 min):**

```text
/grill-me  Read docs/ROADMAP.md Phase <N> and docs/DESIGN.md. Grill me on Phase <N> until
           every open decision is settled.
/to-prd    (creates the PRD issue)
/to-issues (review the proposed split; make sure taste-related items are hitl)
```

**During the phase (agent, semi-autonomous):**

```text
Take the next unblocked afk issue in milestone Phase <N>. Follow CLAUDE.md: branch, test first,
implement, run tests, open a PR. Then continue with the next one. Stop when only hitl or
blocked issues remain, and summarise what needs me.
```

Or for a batch: `ultracode: implement all unblocked afk issues in milestone Phase <N> as
separate branches and PRs, following CLAUDE.md.`

**Your part (where you tap in):**

- Review and merge PRs (play the build, use the F1 debug panel).
- Work the `hitl` issues: drop in art and sounds, pick between options, tune knobs.
- Write feedback as new issues ("SIGH feels weak: bigger shake, deeper sound") so the agent
  picks them up.

**End of a phase:** play it start to finish, run the balance simulator, decide go/no-go
(see each phase's exit gate in `ROADMAP.md`).
