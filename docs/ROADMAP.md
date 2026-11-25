# Roadmap: Now Serving: 1,000,000

A high-level plan to be grilled phase by phase (`/grill-me`), turned into a PRD (`/to-prd`) and
split into GitHub issues (`/to-issues`). Each phase ends with an exit gate: a decision made by
the human after playing the build. Nothing here is final; open questions are listed on purpose
so the grilling has something to bite on.

Legend: **AFK** = agent can do it alone. **HITL** = needs the human (taste, art, sound, feel).

---

## Phase 0: Foundations

**Goal:** an empty but well-structured project the agent can work in safely.

- AFK: Godot project structure as in `CLAUDE.md`; autoload skeletons (GameState, Economy,
  EventBus, SaveSystem, Audio); `NumberFormat` helper.
- AFK: Resource classes for content (`UpgradeData`, `EventData`, `NpcData`, `GossipLine`,
  `DepartmentData`) and a data validator test (every `.tres` loads and has valid fields).
- AFK: gdUnit4 installed, one passing test, CLI command verified and written into `CLAUDE.md`.
- AFK: GitHub labels, milestones, Project board, Actions CI (headless import + tests).
- AFK: F1 debug panel shell (game speed, add currency).
- HITL: approve the folder layout and the data format by looking at one example upgrade `.tres`.

**Exit gate:** CI is green, the agent completed at least one issue end to end (branch → PR → merge).

**Open questions:** Compatibility vs Forward+ renderer? Target resolution (1920×1080 with
scaling)? Mouse-only or also controller/Steam Deck from day one?

---

## Phase 1: Core loop prototype

**Goal:** the first 15 minutes are playable with placeholder art, and the numbers feel right.

- AFK: Economy: Patience, Now Serving, NPS, passive tick, ETA calculation.
- AFK: SIGH button with click feedback hooks (shake, particles, number pop) driven by knobs.
- AFK: split-flap Now Serving display (animated digit flips).
- AFK: clipboard upgrade panel built from `data/upgrades/*.tres`; 15 Waiting Room upgrades.
- AFK: save/load + autosave; offline progress decision implemented once decided.
- AFK: `tools/balance_sim.gd`: greedy-player simulation printing time to each milestone.
- HITL: placeholder look approved (rough doodles are fine); tune SIGH feel; first balance pass.

**Exit gate:** you voluntarily play 15 minutes and want to keep clicking. If not, iterate here.
Do not continue to Phase 2 with a loop that isn't fun.

**Open questions:** offline progress or not? How strong is clicking vs idling at each stage?
Does the ETA joke text change by stage?

---

## Phase 2: The living waiting room

**Goal:** the room is the game, and something funny happens every 10–20 seconds.

- AFK: queue system: customers spawn, walk to the counter, get rejected/served, leave; speed
  scales with NPS (blur at high speed).
- AFK: clickable-object framework (reaction list per object, first-time reward, achievement hook).
- AFK: favour system (request bubble → action → Favours) with 3 favours.
- AFK: gossip feed driven by `data/gossip/*.tres`, filtered by progress.
- AFK: random event system + 3 events (System Is Down, Lunch Break, Golden Ticket).
- AFK: NPC scenes with idle animation slots for the six characters (placeholder sprites).
- HITL: write/approve gossip lines and favour jokes; approve character behaviour timing.

**Exit gate:** watching the screen for 2 minutes without clicking is still entertaining.

**Open questions:** how many NPC lines per character for the demo? Do favours ever fail?
Can the player mute the gossip feed?

---

## Phase 3: Art and audio pass 1

**Goal:** the doodle style is locked and the first room looks and sounds like the real game.

- HITL: style guide (line weight, paper texture, palette of ink colours, font choices).
- HITL: character sheets for the six characters; Waiting Room background; UI paperwork kit.
- HITL: sound set: SIGH variants, DING (stage 1), stamp THUNK, flap clicks, waiting-room music.
- AFK: import pipeline (sprite sheets → AnimatedSprite2D frames), replace placeholders by
  name convention, audio bus setup, volume settings.
- AFK: tooling to preview every animation and sound in one debug scene.

**Exit gate:** a 30-second screen recording you'd be happy to post.

**Open questions:** draw it yourself or commission? Paper texture as shader or image?
Music: commission, license, or generate?

---

## Phase 4: Demo build

**Goal:** a 30–45 minute demo ending at the Stamps unlock, ready for Steam Next Fest.

- AFK: departments 2 (Form Office) and 3 (Department of Stamps) with their mechanics
  (form minigame, stamp chains).
- AFK: building growth + camera zoom-out between floors.
- AFK: settings menu (audio, display, text speed), pause, main menu, demo end screen with
  wishlist call-to-action.
- AFK: export presets for Windows/Linux (and macOS if wanted); build script.
- HITL: art + sound for floors 2–3; demo balance; store page capsule art, trailer, screenshots.

**Exit gate:** 3–5 outside playtesters finish the demo; you've watched at least one play it.

**Open questions:** demo save carries into the full game? Which platforms at launch?

---

## Phase 5: Full game content

**Goal:** all seven departments and the full 3–5 hour arc.

- AFK: departments 4–7 (Complaints, HR & Staffing, Department of Departments, Ministry of
  Waiting) and their mechanics; ~70 upgrades total; 8 events.
- AFK: room-changes-over-time system (beard growth, peeling posters, seasons in the window).
- AFK: character story arcs as data (stage-gated lines, scarf growth, Gary's beard bridge,
  Wrong Queue Man's rival department, No. 999,999 copying upgrades).
- AFK: balance simulator updated; pacing within targets.
- HITL: all new art, sounds, music remixes; joke approval; balance taste pass.

**Exit gate:** a full playthrough in 3.5–5 hours by you, without the debug panel.

---

## Phase 6: The ending

**Goal:** the moment streamers react to.

- AFK: final duel minigame (rhythm/reaction paperwork duel) with difficulty knobs.
- AFK: old-age fail-safe: rival ages after each loss, dies after the 3rd loss, "Next!".
- AFK: walk-to-the-counter sequence, the final DING, "wrong office" punchline, credits,
  post-credits scene.
- HITL: animation, sound and timing of every beat; duel difficulty tuning.

**Exit gate:** playtesters laugh at the punchline (watch them).

---

## Phase 7: Steam integration and polish

- AFK: GodotSteam GDExtension; ~30 achievements wired to the existing achievement hooks;
  Steam Cloud saves; rich presence ("Waiting. Patiently.").
- AFK: Steam Deck controls and UI scale check; performance pass; crash/edge-case sweep.
- AFK: localisation-ready strings (even if launching English-only).
- HITL: final balance, accessibility review (text size, colour-blind check), achievement names.

**Exit gate:** release-candidate build passes a full playthrough on Windows and Steam Deck.

---

## Phase 8: Launch

- HITL: launch date, price and discount, press/streamer key list, launch trailer.
- AFK: release checklist issue, build upload script, day-1 patch branch, bug-report template.

---

## Cross-cutting rules for every phase

- Every phase starts with `/grill-me` on this file's section and ends with an exit gate.
- Feedback from playing becomes issues, not chat messages, so nothing gets lost.
- Placeholder art is fine until Phase 3, but placeholders must be clearly ugly so nobody
  mistakes them for final.
- Scope guard: if a phase grows past ~25 issues, split it.
