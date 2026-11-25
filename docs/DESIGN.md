# Now Serving: 1,000,000 — Game Design Doc

Nov 24, 2026 · @Bence

## Overview

**Now Serving: 1,000,000** is a comedy incremental game about waiting in the world's slowest government office. You hold ticket 1,000,000 and the counter says **Now Serving: 1**. Your job is to close that gap by any absurd means necessary.

| Item | Target |
| --- | --- |
| Genre | Incremental / clicker with a finite ending |
| Price | 2.99 EUR (launch discount to 2.39) |
| Length | 3–5 hours to credits, \~6 with achievements |
| Platform | Steam, PC first; Steam Deck verified |
| Audience | Fans of Hay One Billion, Crack, Moon Sweepers; streamers |
| Tone | Dry bureaucratic satire, silly escalation, never mean |

**The hook in one line:** "You've been waiting 40 years. Time to speed things up."

**Design pillars**

- **The number is the story.** The "Now Serving" display is always on screen and every upgrade visibly moves it.
- **Escalating absurdity.** It starts with sighing loudly and ends with you running a 400-floor ministry.
- **Everything is a form.** Upgrades, unlocks and menus are styled as paperwork, stamps and tickets.
- **One playthrough, one punchline.** A real ending players want to see and talk about.

## Look and camera

The game is 2D, seen from the side as a cut-away building, with a camera that starts close and zooms out as the building grows.

- **Start: close-up.** The waiting room fills the screen: a row of plastic chairs, the counter with its little window, the big split-flap Now Serving display on the wall. Your character sits in a chair, seen from the side, holding ticket 1,000,000.
- **Middle: the building grows.** Each new department is a new floor stacked above, like a dollhouse cross-section (think Tiny Tower or Fallout Shelter, but an office). The camera pulls back with every unlock, so the building gets taller and busier.
- **End: the whole tower.** By the Ministry of Waiting you see the 400-floor building from outside, with clouds and weather near the top and tiny people queueing on every floor.
- **UI as paperwork.** Upgrades are forms on a clipboard panel on the right side, buy buttons are rubber stamps, and the settings menu is a complaint form.

**Why not 3D or first person:** it would cost much more to make, and the joke works best when you can see the whole absurd building at once.

| Art style option | Feel | Cost to make |
| --- | --- | --- |
| Hand-drawn doodle on lined paper | Scrappy and funny, like doodles from a bored office worker | Low |
| Clean flat vector | Bright, readable, mobile-game polish | Medium |
| Pixel art | Retro office, cosy | Medium |

Recommendation: the doodle style. It matches the humour, hides rough edges, and is the cheapest to produce solo.

## Core loop

You earn Patience by waiting and clicking, spend it on ways to speed up the queue, and the faster queue earns more Patience. The loop runs every few seconds:

1. **Click the big "SIGH" button.** Each sigh earns Patience and nudges the queue forward a little.
2. **Wait.** Patience also builds passively, and so does the queue (numbers served per second).
3. **Spend** on upgrades that raise click power, passive speed, or multipliers.
4. **Unlock a new department** when the counter passes a milestone. Each department adds a resource and a mechanic.
5. **Repeat** until Now Serving reaches 1,000,000.

**Resources**

| Resource | How you get it | What it's for |
| --- | --- | --- |
| Patience | Clicking and waiting | Main currency for most upgrades |
| Forms | Form Office, filled by clicking or by clerks | Skip numbers instantly; unlock departments |
| Stamps | Department of Stamps | Multipliers on everything |
| Favours | Bribing clerks (coffee, cake, gossip) | Hire NPC helpers, trigger events on demand |
| Influence | Ministry of Waiting, late game | Buy whole departments; the endgame currency |

**Key stat:** *Numbers per second (NPS)*, shown as a big ticker under the display. Players should always know how many hours until they're served at the current rate, and that estimate should be funny early ("ETA: 312 years").

## Living waiting room

The waiting room is the game, not a background: something funny should happen on screen every 10–20 seconds, so the gaps between upgrades are never a static row of chairs.

**A queue you can see**

- Every number served is a real person. They're called, shuffle to the counter, get rejected ("Wrong form. Next!"), and storm off.
- New weirdos keep arriving: a man carrying a canoe, a mime filling in forms silently, a toddler with ticket 4,000,000.
- At high speeds the queue becomes a blur of people zooming through, which is itself a visible reward.

**Everything is clickable**

- Poke the plant, fix the clock, steal a pen, kick the vending machine, read the posters.
- Each object has a few reactions, a small reward the first time, and some lead to hidden achievements.

**Small favours**

- Characters ask for things: "find my glasses" (they're on her head), "hold my spot", "pretend to be my lawyer".
- Favours are short (5–30 seconds), give the Favours currency, and move each character's story forward.

**The room changes over time**

- Your beard grows, posters peel, the clock gets fixed and breaks again, someone pitches a tent, a birthday party breaks out.
- Seasons pass outside the window, so coming back after a while shows you how long you've been stuck.

**Overheard gossip**

- A speech-bubble feed of NPCs talking to each other: rumours about the queue, running jokes, and small story hints.
- Lines change with progress, so the feed also tells you what's coming next ("I heard there's a Stamp department upstairs...").

## Departments

There are 7 departments, each a new floor of the building with its own mechanic, unlocked in order as Now Serving passes a milestone.

| # | Department | Unlocks at | New mechanic | Joke |
| --- | --- | --- | --- | --- |
| 1 | Waiting Room | Start | Clicking (sigh, cough, tap foot) and passive waiting | The plant in the corner is plastic and also waiting |
| 2 | Form Office | 500 | Fill forms in a quick minigame to skip numbers | Form 27-B requires Form 27-A, which requires Form 27-B |
| 3 | Department of Stamps | 5,000 | Stamp chains: stamp fast for a stacking multiplier | Upgrades end at the Stamp-o-Matic 3000 |
| 4 | Complaints Department | 25,000 | File complaints to remove slow clerks; complaints have their own queue | Complaining about the complaints queue is a separate form |
| 5 | HR & Staffing | 100,000 | Hire people to wait for you; managers automate whole floors | You hire someone to wait for the person waiting for you |
| 6 | Department of Departments | 300,000 | Build your own custom departments from parts | A department that only produces signs saying "Please wait" |
| 7 | Ministry of Waiting | 650,000 | Spend Influence to buy, merge and rename departments | You are now technically your own boss, and still in line |

Each department is a vertical floor in a scrolling building cross-section, so the building visibly grows taller. That growing building is the game's main screenshot and trailer shot.

## Upgrades

The target is about 70 upgrades, 8–12 per department, so a new purchase lands every 1–3 minutes early and every 3–6 minutes late. Below are the starter ideas; each department also gets 3–4 plain "+X%" filler upgrades with funny names.

**Waiting Room**

- Louder Sigh: +1 per click
- Dramatic Cough: clicks have a 5% chance to count x10
- Comfier Chair: passive Patience +50%
- Tap Foot Impatiently: auto-clicks once per second
- Read Every Poster: one-time boost, unlocks the "Literate" achievement
- Fake Phone Call: "Yes, I'm the VIP" – temporary x3 queue speed

**Form Office**

- Pen That Works: forms fill 2x faster
- Carbon Paper: each form counts twice
- Pre-filled Forms (illegal): forms fill themselves, small chance of an audit event
- Pigeon Courier: delivers forms automatically

**Department of Stamps**

- Double Stamp, Stamp Gun, Stamp-o-Matic 3000: escalating multipliers
- Ink Subscription: stamp chains don't break for 5 extra seconds
- Official Seal of Approval: x2 on everything, costs a ridiculous number of forms

**Complaints Department**

- Strongly Worded Letter: removes the slowest clerk for 60 seconds
- Speak to the Manager: unlocks the Manager NPC
- Online Review (1 star): permanent +10% queue speed, the office is ashamed

**HR & Staffing**

- Hire a Professional Waiter (not the restaurant kind)
- Waiter Union: waiters work 25% faster, but strike randomly
- Waiting Manager: automates a whole floor
- Fake Moustache: take a second ticket and wait in two places at once

**Department of Departments and Ministry of Waiting**

- Building Extension: +10 floors
- Time Machine: used only to arrive at the office earlier; huge one-time skip
- Rename the Building: purely cosmetic, players choose the name, and it shows up everywhere

## Characters

Six recurring characters, each with a personality, a visual gag and a small story that runs across the whole game and pays off in the ending.

| Character | Personality and gag | Story across the game | Gameplay |
| --- | --- | --- | --- |
| Doris, the clerk | Never looks up. Files her nails, watches a soap opera on a tiny TV | Running crush on the vending machine refill guy; the soap opera plot mirrors the game | Bribe her with coffee for the first big multiplier; her mood sets queue speed |
| Granny Edith | Sweet, chatty, asks endless questions | Knits one scarf all game; by the end it stretches across every floor and saves you once | Her favours ("find my glasses") give Favours |
| Gary (since 1987) | Tinfoil hat, beard to the floor, conspiracy theories ("there IS no number one million") | His beard keeps growing and later becomes a rope bridge between floors | Tutorial tips disguised as conspiracies |
| Wrong Queue Man | Faces the wall, refuses to leave | Starts his own queue; people join it and it grows into a rival department | Clicking him 100 times unlocks a secret achievement |
| No. 999,999 | Smug fake VIP with sunglasses and a lanyard | Copies every upgrade you buy, always one step ahead | Rival and final boss |
| You | Starts in a neat suit with a ticket | Slowly turns into a castaway: beard, torn suit, a sleeping bag; your face reacts to the ETA | The player character |

All of them sit in the waiting room at the start. Later floors get their own staff, but this cast keeps showing up and comes back for the ending.

## Random events

An event fires roughly every 2–4 minutes. Most are good, a few are setbacks, and setbacks are always recoverable within a minute.

| Event | Effect | Player action |
| --- | --- | --- |
| System Is Down | Queue stops | Click the printer 50 times to reboot |
| Lunch Break | Counter closes for 15 seconds | Nothing; a clock ticks loudly. Upgrade later to shorten it |
| Fire Drill | Everyone leaves | Click fast to cut the line: big skip |
| Display Glitch | Counter jumps back 10,000; NPCs scream | Fill a Form 404 to restore it, with a bonus for speed |
| Doris's Birthday | Cake for everyone | x5 Patience for 30 seconds |
| Audit | Triggered by illegal upgrades | Hide the pre-filled forms in a quick minigame or lose some Forms |
| Golden Ticket | A shiny ticket floats across the screen | Click it for a random big reward |
| New Regulation | A silly rule for 60 seconds ("No sighing") | Play around it for bonus Influence |

The Golden Ticket works like the golden cookie in Cookie Clicker: it's the most-clipped moment in the genre, so it should look and sound special.

## Progression and pacing

The target is about 4 hours to credits, with a new department roughly every 30–50 minutes after the first hour.

&#91;embedded content: Design targets, not measured data · tune after playtests\]

**Pacing rules**

- **First 10 minutes are the hook.** Unlock something every 30–60 seconds; the first department arrives before players get bored.
- **ETA joke as a pacing tool.** The "time until served" estimate should drop from centuries to hours to minutes, so players feel progress even between unlocks.
- **No prestige reset.** These games work as one continuous playthrough; resets would stretch the time without adding fun.
- **Avoid dead zones.** If players wait more than 90 seconds with nothing to buy, add an upgrade or an event there.
- **Last 20 minutes speed up.** The final stretch should feel like a sprint, not a grind; the counter rolling past 900,000 should be chaos.

## Ending

The game ends with a three-beat punchline: you beat your rival, you reach the counter, and it's the wrong office.

1. **Final boss: Ticket 999,999.** At 999,990 the queue freezes and your rival steps up for a "paperwork duel". This is a hard, skill-based fight: a fast rhythm-and-reaction minigame where you stamp, sign and file forms in sequence while he throws red tape, surprise regulations and coffee spills at you. It uses every mechanic you've unlocked.
   - **Winning for real:** he faints dramatically onto the counter, and you get the achievement *Actually Earned It*.
   - **Funny fail-safe:** every time you lose, he gets a step closer to the counter but visibly older (grey hair, then a cane, then a walker). After the third loss he reaches the counter, lifts his ticket in triumph... and dies of old age on the spot. The clerk doesn't look up: *"Next!"* You win anyway.
2. **The walk to the counter.** The whole cast lines the corridor and claps. The music swells. The display flips to **NOW SERVING: 1,000,000** with the biggest DING in the game.
3. **The punchline.** Doris looks at your ticket, pauses, and says: *"Sorry, this is the wrong office."* Hard cut to credits.

**Post-credits scene:** You walk into the office next door. A machine prints your new ticket: **No. 1**. The display reads **Now Serving: 1**. You are called immediately. The screen fades as you say: "...What do I do now?"

The ending is the moment streamers react to and the thing reviews mention, so it needs proper animation and audio even if the rest of the game is simple.

## Feel, audio and humour

Game feel is the product here: every click and every DING has to feel good, because players repeat them thousands of times.

**Feedback**

- Each click gets a small screen bump, a paper particle burst and a number pop.
- The Now Serving display flips like an old split-flap board, so big jumps look spectacular.
- Stamps hit with a heavy THUNK and a little camera shake; chains leave stamp marks all over the screen.

**Audio**

- The DING gets more dramatic as the game goes on: a desk bell, then a church bell, then an orchestra hit, then a choir.
- The waiting room music is a cheesy elevator loop that slowly gets remixed (jazz, then synthwave, then heavy metal by the Ministry).
- NPCs mutter, sigh and complain in gibberish voices, Animal Crossing style.

**Running jokes**

- The plastic plant gets a small upgrade each department (a hat, sunglasses, a tiny ticket).
- Wall posters change as you progress ("Patience is a virtue", "Have you tried waiting harder?").
- The ETA counter makes fun of you ("ETA: after the heat death of the universe").

**Achievement ideas (target \~30)**

- *Literate:* read every poster
- *Real Patience:* leave the game idle for 1 real hour
- *Wrong Queue Solidarity:* click the man in the wrong queue 100 times
- *Bureaucrat:* own 1,000 forms at once
- *Cake Day:* be present for 5 of Doris's birthdays
- *Speedrunner:* get served in under 2 hours

## Scope and launch plan

Build a playable 30-minute prototype first, then grow it to the full game only if that prototype is fun.

**MVP (prototype, \~3–4 weeks of evenings)**

- [ ] Waiting Room + Form Office only
- [ ] Sigh button, Patience, NPS ticker, split-flap display
- [ ] 15 upgrades and 3 events (System Is Down, Lunch Break, Golden Ticket)
- [ ] Doris and Gary
- [ ] Placeholder art, but the final DING sound and click feedback

**Full game**

- [ ] All 7 departments, \~70 upgrades, 8 events, 6 NPCs
- [ ] Ending and post-credits scene
- [ ] \~30 Steam achievements, save system, settings, Steam Deck controls

**Tech:** Godot is a good fit (free, light, great for 2D UI-heavy games). Use big-number handling (doubles are fine up to 1,000,000, but upgrade costs may go higher).

**Steam launch steps**

1. Put up the Steam page early with a GIF of the counter flipping. The page's job is to collect wishlists.
2. Release a free demo (the first 30–45 minutes, ending at the Stamps unlock).
3. Enter Steam Next Fest with the demo.
4. Send keys to small and mid-size streamers who played Hay One Billion and similar games.
5. Post short clips on TikTok, Reels and Shorts (the display glitch and the Fire Drill are good clip candidates).
6. Launch at 2.99 EUR with a 20% launch discount.

**Open questions**

- Art style: clean flat vector, or scrappy hand-drawn "office doodle"?
- Final duel tuning: is three losses the right point for the old-age fail-safe?
