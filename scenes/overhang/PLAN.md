# Overhang: a multiplayer swinging obstacle course

## Run it

```bash
cd scenes/overhang
npm install
npm start      # this computer: http://localhost:8787
npm run lan    # friends on the same network
npm test
```

## Context

You want a new model and an original multiplayer party game built around it. Your reference is Bionic Commando, and what you loved was the swinging. The format is an obstacle course. This plan replaces the Wick plan.

Result: a browser game in `scenes/overhang/` where friends join a room by link and race by grappling arm. All 3D assets are made in Sculta.

## Story

A city hangs upside down from the underside of a floating island. Someone is cutting its cables, one district at a time. You are the line crew: repair workers with one oversized mechanical arm each, and boots too heavy to jump in. Swing to the last anchor before the district falls.

Each course is one district. A line or two of radio chatter before each round tells the story, which ends with the reveal that the cutter used to be on your crew.

## How it plays

- **There is no jump.** You run, hook, swing, and let go. Letting go keeps your speed, so good timing makes you faster.
- **View:** side-on camera with 3D models. Movement stays on a flat plane, which keeps swings easy to read and aim.
- **Controls:** A/D to run and pump the swing, mouse to aim, hold left click or Space to hook a ring, hold right click or Shift to hook a friend, W/S to reel in and out. (Friends got their own button after testing: with one button, the ring behind a friend kept winning.)
- **Friends are hookable.** Hook a player to swing from them or yank them back. They can shake loose, and there is a short cooldown so nobody gets stuck.
- **The collapse:** the course falls away behind the pack. If it catches you, or you fall, you return at the last checkpoint and lose time. Nobody is eliminated or left watching.
- **Match:** 2 to 6 players, three districts, about 90 seconds each. Points for finishing order. Highest total wins.

## Game modes

The host picks the match in the lobby: Mix (race, tethered, Hot Rivet, race), or three rounds of Race, three of Tethered, or two of Hot Rivet. Everything except Race needs two players.

- **Tethered:** random pairs share a 5.5 m rope, and an odd player makes a trio. The team falls, respawns and finishes together. A dangling player holds W to climb, and gets hauled up beside a standing partner. The collapse runs at 75% speed.
- **Hot Rivet:** an arena where one player holds a live rivet with a hidden fuse of 9 to 14 seconds. Hook someone within 6 m to pass it on. No tag backs for 1.5 seconds. Falling off gives you the rivet. After six bangs, fewest burns wins, then least time holding it.

## The three districts

| District | Obstacles |
|---|---|
| Laundry Row | Learn to swing: fixed hooks, clotheslines that sag and bounce, awnings |
| The Tramworks | Moving hooks: trams, a turning gear wheel, swinging signs |
| The Last Anchor | Hooks that break after one use, steam vents that push you, cables snapping on a timer |

Courses are hand-placed data, not randomly generated, so players can learn them and get faster.

## The models

`kit.sp`, in metres, Z-up, with +X as forward.

- **Line worker (the hero model):** short and stocky, with a round helmet and lamp, tool harness, huge boots, and an arm bigger than they are. Separate rigid parts for torso, head, legs, boots, upper arm, forearm and three claw fingers, so no skinning is needed. Suit colour changes per player.
- **City kit:** upside-down houses, platforms, hook points, clothesline posts, awning, tram, gear wheel, sign, steam vent, checkpoint lantern, finish anchor.
- **Look:** warm sunset sky below, dark rock above, brightly painted houses. Every hookable object has the same yellow ring.

## Files

All new, in `scenes/overhang/`:

| File | Purpose |
|---|---|
| `PLAN.md` | This plan |
| `crew.sp`, `kit.sp`, `build.sh` | Sculta sources for the character and the city, and the command that rebuilds their `.glb` and `.png` files |
| `sim.js` | Movement, rope physics, obstacles and scoring. Fixed step, no rendering, shared by browser and server |
| `courses.js` | The three districts as data |
| `sim.test.mjs` | Node tests |
| `server.mjs` | Serves the page and runs rooms over WebSocket |
| `net.js` | Sends inputs, predicts your own player, smooths the others |
| `crew.js`, `world.js` | Character animation and course rendering |
| `audio.js` | Synthesised sound |
| `index.html` | Lobby, HUD, camera, results |
| `package.json` | The one new dependency, `ws`, kept out of the published root package |

Rendering uses Three.js 0.170 from the CDN, like the repo's existing scene. Nothing in `crates/` changes.

**Networking:** the server runs `sim.js` and has the final say. Your own swing is predicted locally so it responds at once.

## Build order

1. Create the branch `feature/overhang` and save this plan in the project as `scenes/overhang/PLAN.md`. That copy is the one kept up to date from then on.
2. Model the line worker, render it, and refine until the silhouette is right.
3. Build a one-player test area and tune the swing. **Nothing else starts until swinging feels good**, because the whole game depends on it.
4. Build Laundry Row with checkpoints, the collapse and a finish.
5. Add rooms and online play, then hooking other players.
6. Build the other two districts, scoring, story lines, lobby and sound.
7. Test and tune, then commit on the branch. No push or merge.

## Not in this version

Internet hosting, accounts, matchmaking, combat, a level editor, and touch controls. Rooms work on your computer and local network. Playing over the internet needs hosting, which is a separate decision for you.

## Risks

- **R1: The swing feels wrong.** Step 3 exists to catch this early. Gravity, reel speed and release boost are named constants.
- **R2: Hooking a friend feels laggy.** The server decides those hooks. If it still feels bad, the fallback is a quick tug instead of a full swing.
- **R3: Players bunch up and block each other.** Players pass through one another, and only the claw interacts.

## Verification

- `build.sh` passes with `--strict`, and Sculta's lint shows no unintended floating or overlapping parts. Check rendered views of the character from several angles.
- `node --test` passes. It covers: the same inputs replay identically, the rope never stretches past its length, release keeps speed, checkpoints and the collapse work, and scoring is correct.
- A scripted player finishes all three courses, which proves each one can be completed.
- Two browser windows play a full match in one room, including hooking each other, leaving and rejoining. Repeat with 100 ms of added delay.
- No console errors, and a steady frame rate with six players.
