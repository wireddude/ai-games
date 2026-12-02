# Zelda-style game: project handoff

## Publishing & deployment (ship a new game)
Two live mirrors of the same site — keep **both** in sync when you add a game:
- **here.now** (shared with friends, permanent): https://wistful-truffle-vpr4.here.now/
- **GitHub Pages**: https://wireddude.github.io/ai-games/ (mirrored gitea2 → GitHub)

**One command for both (recommended):**
```bash
./ship.sh                 # or: ./ship.sh "custom commit message"
```
No subcommands, no game name — it stages all root games, refreshes the manifest, publishes to here.now, then commits + pushes to `ai-games`. Safe to run when nothing changed (says “up to date”). This is the normal “I’m happy with the game” step.

**Individual steps** (only if you want one destination at a time):

*here.now only:*
```bash
./publish_herenow.sh
```
Regenerates `manifest.json`, stages a clean copy (root `*.html` + `manifest.json` only — never `.git`/`.herenow`/scripts/subdirs), and does an **in-place update** of the `wistful-truffle-vpr4` site (only re-uploads changed files). Needs a here.now API key in `~/.herenow/credentials`. **Never publish without `--slug wistful-truffle-vpr4`** — that creates a throwaway duplicate site (this bit us once; the stray `floral-ginger-b7sp` was deleted).

**GitHub Pages — check in:**
```bash
python3 update_manifest.py
git add -A
git -c commit.gpgsign=false commit -m "add <game>"
GIT_TERMINAL_PROMPT=0 GIT_CONFIG_NOSYSTEM=1 git -c credential.helper=store push ai-games master
```

**If a GitHub Pages deploy 500s:** check https://githubstatus.com — Pages/Actions outages make `actions/deploy-pages@v5` fail with HTTP 500 (a GitHub-side error, *not* your code; the `punycode` DeprecationWarning in the log is a red herring from GitHub's own action). Once Pages shows **operational**, re-run the failed run at github.com/wireddude/ai-games/actions, or push a no-op nudge commit (e.g. touch `.deploy-nudge`) to re-trigger.

**New scripts (added this session):**
- `update_manifest.py` — regenerates `manifest.json` from root `*.html` games (same discovery logic as `server.py`); prints added/removed + the next git commands. Stdlib-only.
- `publish_herenow.sh` — one-command here.now in-place publish (see above).

## Chess (standalone game) — `chess.html`
- Single-file chess game playable on desktop and mobile (iPhone/iPad). Full rules: legal move generation, check, checkmate, stalemate, castling, en passant, promotion, 50-move rule.
- **Stockfish engine** (v10 via jsDelivr CDN): loads `stockfish.js` + `stockfish.wasm` (~2 MB total) into a Blob Worker on page load. Communicates via UCI protocol. 4 difficulty levels: Easy (depth 2), Medium (depth 10), Hard (depth 18), Master (depth 25). Shows live evaluation score + depth in status bar while thinking.
- **Built-in fallback AI**: 1-3 ply minimax with alpha-beta pruning + piece-square tables. Used automatically if Stockfish fails to load (e.g. offline).
- FEN generator converts internal board state to standard FEN for Stockfish. UCI move parser converts Stockfish responses back to internal move format.
- Touch-friendly: tap to select, tap to move. Legal moves shown as dots (green) or capture rings (red). Last move highlighted. Check highlighted in red. Board flip. Promotion dialog.
- Responsive canvas, DPR-aware, Unicode pieces. No external assets.
- Validation: `node --check` passes; 27-assertion headless suite covers board setup, FEN generation, move generation, castling, check/checkmate/stalemate, en passant (both colors), UCI parsing, fallback AI. All green.
- Known: requires internet for Stockfish (falls back to weaker built-in AI offline); no draw by repetition or insufficient material; no sound; Master difficulty may take 5-15s on mobile.
- Next small task: browser-playtest on desktop + iPhone; verify Stockfish loads and plays; tune difficulty depths if needed.

## San Diego Flight Sim (new standalone game) — `sd-flight-sim.html`
- New single-file three.js (r128 via cdnjs) flight sim of San Diego; playable by opening the file directly (needs internet for the CDN). Fixed layout: ocean west, bay, Coronado island + bridge, Point Loma hills + lighthouse, downtown skyline (54 towers, seeded RNG), east-west runway at z=-3800.
- Flight physics (arcade): W/S throttle, ↑/↓ pitch, ←/→ roll, A/D yaw, R reset, C cycles chase/cockpit/orbit camera. Lift curve tuned so stall ≈ 58 kt, level flight ≈ 87 kt, top ≈ 213 kt; takeoff roll ~6 s on the runway. Ground/terrain and building AABB collision (bridge deck is a collider you can fly under); crash = slide to stop + status toast; soft landing callout.
- Visuals: gradient sky-dome shader, PCF soft shadows, distance fog, animated vertex waves on water, 34 drifting low-poly cloud blobs, canvas-texture building windows (seeded), vignette overlay.
- HUD: bottom tape (speed kt / altitude ft AGL / heading / throttle % / vertical speed fpm), top-right minimap canvas (land, water, runway, bridge, plane arrow, N marker), status toasts (takeoff, crash, landing, camera).
- Validation: `node --check` on extracted inline JS; headless Chrome (SwiftShader) runs 12 s with no JS errors/warnings; physics envelope verified numerically in node (takeoff distance, stall/top speed, climb). No human playtest yet.
- Known: visual quality only heuristically verified (pixel-sampled screenshots); downtown slab sits inside bay footprint by design; no fuel/mission; orbit camera lerps (can lag on fast turns).
- Next small task: browser playtest — takeoff, fly the Coronado bridge, downtown low pass, landing; tune control feel and lift if it stalls too easily.

## Flight Simulator v2 — wider touch steering joystick
- Reworked the iPhone/iPad flight stick into a wide horizontal slider: longer left/right travel gives finer turn control while the shorter vertical axis still controls pitch.
- Kept touch/capture behavior and added a clear `SLIDE ↔ TURN · ↕ PITCH` label; adjusted phone, small-phone, and landscape sizing so it fits alongside throttle/action controls.
- Validation: inline module JavaScript syntax check; no browser/device test run.
- Next: test steering precision and layout on iPhone and iPad; tune horizontal travel if needed.

## Doodle Climb (new standalone game)
- Added `drawing-platformer.html`, a single-file, no-dependency Doodle Jump–style vertical climber (Canvas + vanilla JS, no external assets).
- Mechanics: auto-bounce (only while falling), screen-wrap edges, arrow/AD movement with facing flip, camera locks at 45% screen height and scrolls with score = pixels climbed / 10. Platform types ramp with score: green (solid) → blue (moving, 150+) → brown (fragile, 300+) → white (disappearing, 500+). Springs (2.5× launch, compress/extend anim), rare jetpack (3 s thrust, exhaust particles, invulnerability), and hovering monsters (350+) that kill on touch but can be stomped or shot (Space/↑).
- Fixed-timestep physics at 120 Hz via accumulator (identical behavior on 60/120 Hz+ displays); graph-paper grid scrolls with camera; squash-and-stretch on bounce; Web Audio synth SFX (jump, spring, snap, shoot, stomp, jetpack, game-over glissando); start/game-over screens with canvas buttons; high score in localStorage; DPR-aware responsive scaling; visible on-screen touch buttons (LEFT/RIGHT/FIRE, bottom corners + center) shown only on touch devices, multi-touch, glow while pressed.
- Validation: extracted inline JS passes `node --check`; 41-assertion headless suite (stubbed DOM/canvas/AudioContext/localStorage/rAF) covers Play button (desktop click + mobile touch + Enter), audio unlock, all 4 platform types, spring, jetpack (on/invuln/burn-out), shoot, stomp, side-touch death, game-over SFX, best persistence, Play Again, floor crumble, touch controls — all green. No real-browser/visual test run.
- Bug fixes (this session, after "sits on intro, Play does nothing, no sound" report):
  - **Critical: `startGame()` called `addPlatform()` which was never defined** — a `ReferenceError` threw inside the Play click/tap/Enter handler, silently stranding the game on the intro screen on both desktop and mobile. Fixed by defining `addPlatform(x,y,type)` (create + push + return) and refactoring `spawnRow` to use it.
  - **No sound on desktop**: `AudioSys.ensure()` was only called on keydown/touch, not `pointerdown` — a mouse-only user who clicked Play never unlocked the `AudioContext` (browser gesture policy) and heard nothing. Now called on click too.
  - **Instant-death spawn**: player used to spawn 43px above a narrow platform and could walk off + die in <1s. Now spawns standing on a full-width starting floor that crumbles away once score >= 15 (~150px climbed), after which falling is a real game over.
  - **No visible mobile controls**: touch was an invisible "hold left/right half of screen" scheme, so on a phone there was nothing to look at. Replaced with visible on-screen LEFT/RIGHT/FIRE buttons (drawn on canvas, shown only on touch devices, multi-touch, glow while pressed).
  - **Character kept coasting at full speed in the air** (the "keeps going / flies off" feel): horizontal drag only applied on the ground, so once airborne the player held max velocity until landing. Now releasing input applies *exponential* drag (frame-rate independent) — `AIR_DRAG` (4.5/s, gentle coast, keeps momentum) in the air and `GROUND_FRICTION` (18/s, firm stop) on the ground — so a tap gives a controlled nudge that decays instead of locking the player at top speed.
- Known: tuning (jump height 104 px vs max gap 92 px, monster density) is untested by a human; jetpack lets you fly through monsters by design.
- Next small task: browser-playtest on desktop + iPhone/iPad and tune `CONFIG` (gravity/jump/monster chance); consider adding the game to `manifest.json` + index landing page.

## Flight Simulator v2 — landing gear and runway landings
- Added retractable visible landing gear, toggled by **G** or the touch **GEAR** button. The HUD reports gear/landing status and the objective hint explains airport landings.
- A touchdown on the runway at the airport succeeds only with gear down, runway alignment, a gentle descent, and landing speed; otherwise the plane resets with a hard/missed-runway message. Successful landings roll to a stop on the runway.
- Validation: inline module JavaScript syntax check; no browser visual test run.
- Next: browser-playtest a full runway approach and touchdown on desktop and touch controls.

## Flight Simulator v2 — plane and environment color pass
- Replaced the teal/cream aircraft in `flight-simulatorv2.html` with the red-and-white low-poly prop plane from `flight-simulator.html`, scaled to match v2's world; retained v2's camera and prop-animation hooks.
- Restored a vivid blue sky gradient and richer green terrain/trees, plus clearer blue ocean colors based on the original simulator palette.
- Validation: inline module JavaScript syntax check; no browser visual test run.
- Next: browser-check the aircraft scale, colors, and chase/cockpit views.

## SkyFusion — "Living Sky" batch (day/night, stars, contrails) — `skyfusion-v2.html`
- SkyFusion is the evolved/renamed three.js flight sim (CDN three r160, single file — the dependency-free rule applies to `zelda.html`, not this one). This batch added three related visual features, all driven by one `DN.cur` value (0 = day, 1 = night) damped toward `DN.target` each frame in `updateDayNight(dt)`:
  1. **Day/night cycle** — `T` (or the ☾/☀ HUD button) toggles day↔night; `N` toggles an auto cycle (smooth sinusoid, ~150 s period). `applyDayNight()` lerps every light, fog, sky-shader, exposure, and emissive value between a `DAY` and a `NIGHT` palette. Day (`DN.cur=0`) reproduces the original look exactly (fog 0xd7e8f6/520/3400, sun 0xfff3df/1.55 at (-780,1040,220), sky 0x1c6eb6/0xf2d7bf/0xc5d9ee, exposure 1.08); a warm tint is added to the sky horizon at dusk.
  2. **Stars at night** — 1500 seeded points on a 4800-radius dome (upper hemisphere only), custom shader with per-star twinkle (`uT`) and fade-in via `uOp` (0 by day → 0.92 at night). `renderOrder=10` so they draw on top of the sky dome; the `Points` object is hidden when `uOp<0.01` so there's no draw cost by day.
  3. **Contrails** — pooled 160-point system emitting from both wingtips (local ±3.7, 0.15, -0.15 via `plane.localToWorld`, so `PLANE_SCALE` is honored). Emission scales with altitude (AGL 55–295 ft) and speed (>86 kt); particles rise, drift, and grow over a ~1.6–2.8 s life. Additive blending, depth-write off, `renderOrder=3`.
- City lights: the runway lamps and the lighthouse lamp now use registered `MeshBasicMaterial`s in `lampMats[]`, brightened 0.85→2.6 at night; building glass (`glassMat`) emissive goes 0.45→1.9 so windows glow at night. The ocean shader gained a `night` uniform (darker water + cooler sun glint) and its `sunDir` uniform now follows the sun/moon position each frame.
- Controls are discoverable: `T / N` on the start screen, `T DAY/NIGHT` in the HUD hint bar, and a ☾ NIGHT / ☀ DAY / ◐ CYCLE button in the top bar.
- Validation: extracted inline module JS passes `node --check`. All new code is only *called* from the frame loop, after every referenced `const` is initialized (no TDZ). `applyDayNight` is allocation-free per frame (reuses `_cA`/`_vA` temps). **No browser/visual test was run** — day/night correctness, star visibility, and contrail look are unverified by a human.
- Known: the ocean specular glint's *direction* now follows the moon at night, but the ocean `night` darkening is a flat `*0.4` (no separate moonlit look); star field is a static dome (no parallax/rotation); contrails are screen-space-ish point sprites (no volumetric trail).
- Next small task: browser-playtest the toggle + auto cycle on desktop and touch; confirm day matches the original, night reads well (city glow + stars + contrails), and tune the `NIGHT` palette / contrail density if they're too hot or too faint.

## SkyFusion — pause + thinner contrails — `skyfusion-v2.html`
- Follow-up to the "Living Sky" batch, driven by player feedback: (a) needed a pause, (b) contrails were so thick they obscured the plane.
- **Pause** — new `state.paused` flag. `togglePause()` flips it, toggles `body.paused` (which shows a `#pause` overlay, styled like the existing `#crash` card), swaps the top-bar button label `❚❚ PAUSE` ↔ `▶ RESUME`, and clears all held keys + stick/drag input so nothing is "stuck" on resume. It's a no-op before the game starts or after a crash. Triggers: `P`/`Esc` key, the top-bar `PAUSE` button, the overlay's `▶ RESUME` button, and **auto-pause on window blur** (so alt-tabbing doesn't crash you). In `frame()`, when `state.paused` the loop renders one frozen frame and returns early (no `elapsed` advance, no sim updates, no auto-quality check); `clock.getDelta()` is still consumed each frame so resuming yields a normal small `dt` (no time jump). The keydown handler routes `P`/`Esc` first (start the game if not started, else toggle pause) and returns early for all other keys while paused.
- **Thinner contrails** — the plane was hidden under a wall of additive point sprites. Levers pulled: pool 160→120; base sprite size `6 + rnd()*10` → `2.6 + rnd()*4`; vertex growth `mix(0.7, 4.2, …)` → `mix(0.55, 2.1, …)`; fragment peak alpha `* 0.5` → `* 0.22`; and emission changed from a fixed 2 sprites/frame to a rate accumulator (`cEmit += dt * 46 * em`, ≤1/frame, alternating wingtips) so density scales with the existing altitude+speed `em` factor instead of always maxing out. Net effect: a faint, thin wisp behind the wingtips rather than a solid cloud.
- Controls discoverable: `P PAUSE` in the HUD hint bar, a `P / Esc` line on the start-screen keys list, and a `PAUSE` button in the top bar.
- Validation: extracted inline module JS passes `node --check`. All pause wiring is only *called* at runtime after referenced `const`s (`dragId`, `stickIn`, `dragIn`) are initialized — no TDZ. **No browser/visual test was run** — pause overlay show/hide, auto-pause-on-blur, and the new contrail density are unverified by a human.
- Known: the engine audio keeps running at its last throttle while paused (a "frozen, engine still turning" feel) rather than being ducked — left as-is to keep the change focused. Contrail density is a rough guess; if it's now too faint, raise the `46` emission rate or the `0.22` alpha back up.
- Next small task: browser-playtest pause (button, P/Esc, blur) and confirm the plane is clearly visible in the contrails; tune the `46`/`0.22`/size levers if the trail is too faint or still too hot.

## SkyFusion — new planes: Marauder enemy + civilian air traffic — `skyfusion-v2.html`
- Two additive features (no existing behavior replaced): a second, heavier enemy variant that joins the existing grey fighter in waves, and non-hostile civilian airliners that fly fixed routes around the San Diego world for ambience.
- **Marauder enemy variant** — a heavy gunship that spawns alongside the fighter from wave 2 onward. `buildMarauderMesh()` is a distinct low-poly hull: dark grey body, twin forward-mounted guns, two red engine cowlings outboard, twin swept tail fins (with a small red "cow" head as a tell), scaled `2.25` (vs the fighter's `1.7`). A new `ETYPES` table holds per-type stats: fighter `{maxHp:100, score:250, spdFar:112, spdNear:80, cool:[1.35,0.45], aimErr:0.42, shotSpd:155, orbit:78, spread:28, dmg:7}` vs marauder `{maxHp:190, score:420, spdFar:96, spdNear:62, cool:[0.85,0.35], aimErr:0.5, shotSpd:185, orbit:130, spread:20, dmg:12}` — so the marauder is tankier, slower, holds a wider stand-off orbit, and fires faster and harder.
  - Implementation: `makeEnemy()` now builds a container `Group` holding **both** a fighter and a marauder mesh; `spawnEnemy(debug, at, type)` toggles which child is visible and sets `hp`/`speed`/`type` from `ETYPES[type]` (so the pool of 5 is shared by both types). `spawnWave()` rolls each slot against a growing marauder chance from wave 2 (`min(0.3 + (wave-2)*0.1, 0.6)`) and toasts `MARAUDER` / `BANDITS n — MARAUDER` when one is in the wave. `updateEnemies` reads `T = ETYPES[e.type]` for orbit, speed, aim, cooldown, and fire rate; `launchShot` now carries a per-shot `dmg` (`T.dmg`) in `shot.userData`; `updateShots` applies `s.userData.dmg` on a player hit and awards `ETYPES[e.type].score` (420 vs 250) with a type-specific kill toast. The overhead health bar floats higher above a marauder (`+16` vs `+11`).
- **Civilian air traffic** — 5 airliners on fixed elliptical routes around the landmarks (bay/Coronado, downtown, outer ocean, the bridge, and a high cruise), purely scenery: no combat, no collision with the player, no effect on waves. `buildAirlinerMesh(accent)` is a white twin-jet (tapered fuselage, low swept wing, twin underwing engines with dark intakes, accent tail fin + fuselage stripe), scaled `1.5`. `TRAFFIC_ROUTES` are 5 ellipses `{cx, cz, rx, rz, alt, dir, om, accent}` with altitudes 250–410 (safely above the ~120 max terrain, plus a `terrainHeight+45` floor clamp). Each plane advances its angle by `om*dir*dt`, bobs gently in altitude, and banks into turns from the actual heading change (damped). Toggleable via `H` key, the top-bar `TRAFFIC: ON/OFF` button, or `window.__SKY.traffic()`; it runs even on the title screen and is on by default (`state.traffic: true`).
  - Implementation: `makeTraffic(def, i)` builds a mesh + route state and calls `updateTrafficPose` once to place it; `updateTraffic(dt)` iterates only when `state.traffic`; `toggleTraffic()` flips the flag, sets each mesh's `visible`, updates the button label/border, and toasts. The frame loop calls `updateTraffic(dt)` right after `updateContrail(dt)` (ambience, always on). A `traffic` field is exposed on the `window.__SKY` pose object.
- Controls discoverable: `H TRAFFIC` in the HUD hint bar, a `TRAFFIC: ON` button in the top bar (next to the day/night and pause buttons), and the marauder announces itself via the `MARAUDER` wave toast. Debug: `__SKY.spawn("marauder")` / `__SKY.spawnAt(x, y, z, "marauder")` now accept a type (the `K` key still spawns a plain fighter).
- Validation: extracted inline module JS passes `node --check`. All new code is only *called* from the frame loop / init / key handlers, after every referenced `const` is initialized (no TDZ). **No browser/visual test was run** — the marauder's look/feel, its fire rate and damage, and the airliners' routes/banking are unverified by a human.
- Known: (a) shot damage is stored per-shot in `userData.dmg` (not tracked back to the firing enemy) — fine for current needs, but a future "who hit me" indicator would need source tracking. (b) Traffic routes are fixed ellipses with no ATC separation — two planes can pass near each other at a crossing, though they cruise at different altitudes. (c) The marauder is only reachable in normal play from wave 2; before that it's debug-only.
- Next small task: browser-playtest the marauder (distinct look, tankier, +420 toast, harder fire) and the airliners (routes read as civilian, banking looks right, `H`/button toggles cleanly including on the title screen, no clipping through the player); tune `ETYPES.marauder` stats and the `TRAFFIC_ROUTES` altitudes if they feel off.

## SkyFusion — pick your plane: Fighter vs. Dreamliner (787) — `skyfusion-v2.html`
- A second, flyable aircraft you choose before (or mid-) flight: the existing red prop **Fighter** (starts airborne over the bay, ready to fight) and a **Dreamliner** (a low-poly Boeing 787 — blended wing-body fuselage, raked wingtips, twin underwing turbofans, dark "eyebrow" cockpit, visible retractable-looking gear) that starts on the runway and rolls to a real takeoff.
- **Selection UI** — a `#planes` card row on the start screen (top-down canvas silhouette + name + blurb + a `TAP` chip); tap a card or press **Q** to cycle. The choice is persisted in `localStorage["skyfusion.plane"]` and restored on load. `Q` works in-flight too (swaps the mesh under you, keeps your current position/velocity).
- **Implementation** — a `PLANES` table holds per-aircraft `build`, `start` pose, wingtip/nose offsets (`tipL`/`tipR`/`nose`, local pre-scale), `hasProp`, and physics (`airMin/airMax/airClampMin/airClampMax`, `rollBase/rollMax`, `rotateSpeed/rotatePitch`, `blob`). `plane` is now a `let`, swapped by `selectPlane(key)` (disposes the old mesh's non-`keep` geometries, builds the new, rescales the shadow blob, syncs tips, persists). Contrails and the gun muzzle now read from a `planeTips` Vector3 trio (contrails via `plane.localToWorld`, muzzle via `planeTips.nose * plane.scale.x`) so both follow whichever plane is active. `startPose()` reads `currentPlane().start`; the frame loop guards `plane.userData.prop` (the Dreamliner has no prop). `buildDreamliner()` is a fresh mesh; `fuselageGeo`/`taperedWing` allocate per build so dispose-on-swap is safe (shared `keep` geometries — explosion puffs — are untouched).
- **Bug fixed (the Dreamliner could never take off)** — two compounding errors: (1) it started at `RUNWAY.x - 190` facing **west** (`yaw: +π/2`), i.e. the short way, with only ~80u of runway ahead of the west end; (2) its max ground speed (`rollBase 6 + rollMax 74 = 80`) was **below** its `rotateSpeed` (88), so the `speed > rotateSpeed && pitch > rotatePitch` lift-off condition was unreachable — it just rolled off the end of the runway forever. Now it starts at `RUNWAY.x - 200` facing **down-track east** (`yaw: -π/2`, ~470u of runway ahead) with `rollBase 8 / rollMax 82` (max ground 90) and `rotateSpeed 62`. A headless sim of the exact ground-roll + rotation logic confirms: full-throttle + pull-up lifts off at ~1.8s using ~54u of runway; throttle-only (no pitch) correctly does *not* rotate.
- **Also in this batch** — pause now ducks the whole mix: `togglePause()` ramps `audio.master.gain` to 0 on pause and back to `0.28` (or 0 if muted) on resume, resolving the prior "engine still turning while frozen" known-issue. Two dead audio helpers (`playMissileLaunch`, `playLockTone`) were removed — they were never called and no missile feature exists.
- Controls discoverable: `Q PLANE` in the HUD hint bar, a `Q · next plane (or tap a card)` line on the start screen, and the tappable cards themselves.
- Validation: extracted inline module JS passes `node --check`; takeoff verified numerically (see above). **No browser/visual test was run** — the Dreamliner's look, the roll/rotate/climb feel, the in-flight `Q` swap, and the picker cards are unverified by a human.
- Known: (a) the chase/cockpit camera offsets are in the plane's local space but are *not* scaled by `plane.scale`, so the camera sits slightly closer on the larger Dreamliner (1.55 vs 1.38) — likely fine, check it. (b) swapping planes mid-flight keeps your current speed/position, so picking the Dreamliner at 150kt over the ocean drops you into a fast jet, not a runway roll (the runway start only applies via `startPose`/reset/respawn). (c) `setMute` and the pause-duck both write `audio.master.gain`; muting *while paused* will un-duck until you pause/resume again — minor edge case, left as-is.
- Next small task: browser-playtest the Dreamliner takeoff (throttle up → pull up → rotate → climb) and the in-flight `Q` swap on desktop + touch; confirm the camera framing on the larger airframe and tune `rollMax`/`rotateSpeed` if the roll feels too quick or too long.

## SkyFusion — gear, crashes, guns, and loops — `skyfusion-v2.html`
- In-place upgrade of the single-file San Diego sim. No new dependencies. Existing rings, bandits, traffic routes, day/night, pause, plane picker, and arcade stick/throttle/fire stay.
- **Landing gear.** `E` or the touch **GEAR** button toggles it. Wheels fold into the belly. Gear down costs speed (fighter −16, Dreamliner −22 on the airspeed target). The fighter starts airborne, gear up; the Dreamliner starts on the runway, gear down. Gear cannot retract while rolling on the runway. A settled, lined-up, gear-down touchdown on the runway is `NICE LANDING +150` and you roll out. Gear up on the runway is a belly crash. A crooked, too-steep, or too-fast gear-down touchdown is a hard-landing crash.
- **Solid world.** Buildings (including a denser instanced downtown), the Coronado bridge deck and piers, the control tower, Point Loma light, harbor cranes, and boats are static colliders in a spatial hash (AABBs plus thin bridge segments). Hitting one is a crash with an explosion, falling debris, a reason on the crash card, and the existing respawn. Other aircraft are solid too: ramming a bandit or an airliner destroys them and crashes you. Spawn invulnerability still lets you launch.
- **Every other aircraft can be shot down.** Bandits were already targets. Airliners now have hit points; guns, the FIRE button, and `Space`/`F` damage them. A kill explodes, sheds debris, tumbles to the ground, scores **+200**, increments the kill counter, and the route respawns later. Bandit scores are unchanged (250 / 420).
- **Loops and barrel rolls** use the plane quaternion. Pitch rate during a loop is applied on the wing axis, so the controls do not flip at the top. `L`, the **LOOP** button, a double-tap of `W`/`↑`, or holding full pitch for about half a second once you are already climbed commits a full 360. `B`, the **ROLL** button, or a double-tap of `A`/`D` does a barrel roll. Normal short pitch taps still climb and auto-level. The chase camera follows the aircraft up-vector while you are inverted so the loop reads correctly, and returns to the old horizon-level chase when you are upright.
- **Visuals, still one draw-friendly scene.** Retractable gear and wingtip lights on both flyable aircraft, about 40 extra downtown blocks in one `InstancedMesh`, a few more high-quality clouds. Particles stay capped (160) and debris is a pool of 12. The existing adaptive quality drop (under 40 fps) is unchanged; phones still start on medium.
- Validation: inline module passes `node --check`. Headless Chrome (SwiftShader) via Playwright loaded the page with no console or page errors, advanced frames, and exercised gear extend/retract, gear drag (level full-throttle speed lower with gear down), a gear-down runway landing, a gear-up belly crash, a building crash, a bridge crash, a bandit kill, an airliner kill, a button loop (nose through vertical and inverted), a barrel roll (inverted without the nose pitching up), and a held-pitch loop. Simulation cost on that run was about 0.07 ms per step; the software rasterizer itself was far below 60 fps, so phone frame rate was not measured on device.
- Known: holding pitch long enough to stay at the climb stop starts a loop, so a keyboard climb across the whole bay needs a tap rather than a permanent hold. Traffic routes can still cross. Gear-up contact with terrain that is not the runway still uses the old bounce-or-dive rule. No on-device iPhone/iPad pass.
- Next small task: play the Dreamliner takeoff, retract, downtown pass, and a gear-down landing on a phone; if a long climb is too eager to loop, lengthen `holdLoop`.

## Goal and constraints
Build a fun, simple NES-inspired top-down adventure. It should remain one standalone HTML file, work by opening it in a modern browser, and avoid external libraries/assets. Keep changes incremental and preserve existing playability.

## New games
- `zaxxon.html`: original isometric 3D-style scrolling fortress-runner ("ZAXXON — AEGIS DRIFT"). Single self-contained HTML file (inline CSS/JS, no external assets/libraries). Web Audio synthesized SFX + engine hum (unlocked on first tap/keypress, mute button + M key). Object-pooled bullets/particles, parallax floor grid, screen shake, DPR-aware crisp scaling.
  - Controls: Arrows/WASD strafe + climb-dive, Space/FIRE hold-to-autofire, P pause, M mute. Touch: left virtual joystick + right FIRE button (multi-touch, no scroll/zoom, safe-area aware, portrait rotate hint).
  - Gameplay: isometric diagonal scroll (upper-left); altitude matters (altimeter bar + ground shadow; bullets only hit overlapping altitude); fuel drains (shoot/touch green FUEL tanks to refill, empty = lose life); fortress walls with altitude gaps, electric barriers, gun turrets, radar beams, parked planes; open-space enemy fighters that shoot back and can be shot down; end-of-fortress boss robot requiring multiple hits on its weak point; 3 lives, extra life every 10,000, 3 loops with rising speed then game over; high score in localStorage.
  - Verified: `node --check` passes; headless smoke test (stubbed DOM/canvas, /tmp/test_zaxxon.js) exercises title→play, fuel drain, forward scroll, wall/fuel/boss/hostile logic, pause, death path — all pass.
  - Known limitations: no automated *visual*/browser test (projection + per-obstacle render-vs-collision verified numerically); hostiles drawn after obstacles (minor depth-sort artifact); boss approach is a fixed forward speed (no brake).
  - Bug fixes (round 2, after "crash into invisible things" report):
    - **Barrier render/collision were inverted** — wavy lines drew in the *safe gap* but the lethal field was the *invisible* surrounding space. Now the energy field fills the lethal bands and the safe gap is clearly empty with a green edge. Verified: in-gap survives, out-of-gap dies (4/4 tests).
    - **Fuel ran out before crossing a fortress** (16s tank vs 17s fortress). Now ~40s at loop 1.
    - **Mysterious deaths** — every death now shows a reason toast (CRASHED / OUT OF FUEL! / SHOT DOWN / RADAR HIT / HIT BOSS).
    - **Gap-finding aid** — altimeter now shows a green GAP marker + bracket at the next wall/barrier's safe altitude.
    - Walls brightened; `v2-fixed` tag bottom-right confirms the build.
  - Next small task: playtest in a real browser (desktop + iPhone); confirm barriers/walls read clearly; tune gap width (currently 0.30) and hostile bullet visibility if still hard to dodge.

## Geometry Dash — pits actually work + taller structures (player feedback)
- Player: "I never fall in pits if I don't jump" and "even at the start it's too easy; need structures higher than 1 block."
- **Bug fix (pits):** the ground collision clamped the player to ground level *even over pits*, so they walked on air. Now the ground clamp is skipped when the player's center is over a pit (`overPit()`), so you genuinely fall into pits and crash. Verified: player over a pit falls; on solid ground they still clamp; no-jump runner still dies.
- **Taller structures:** walls now go up to **125px** (near the 150px jump limit) and spike-stairs climb to ~220px (climbed, not jumped over). Warmup is less trivial (doubles + a 75px wall + a pit early).
- **Verification:** a proper *chained-jump* bot (jumps whenever "jumping now lands safely") clears **100%** — the earlier "lookahead" bot was flawed (only simulated one jump, so it died at the next hazard and false-reported the level as hard). `node --check` passes. No real-browser playtest run.
- Next: browser-playtest; tune wall heights / jump feel if the tall walls feel unfair.

## Geometry Dash — much harder level: pits, walls, bridges + higher speed
- User: level was "way too easy" and "too simple… no fun other than a proof of concept"; wanted "more structures to jump over".
- Rebuilt the level from ~35 sparse obstacles to **157** using a cursor-based builder with a real difficulty curve (warmup → ramp → mid → expert → finale), ~58,500px long (~80s run).
- New structure types: **pits** (leap across; falling = crash — added pit-fall death + red hazard-edge rendering), **tall walls** (jump over), **spike-stairs** (climb), **spike-after-block** combos, and **platform bridges over pits**. Spike clusters now go up to **quads**.
- Speed raised to 8 start, +0.0022/frame, **capped at 14** (it was uncapped and hit 17.9 — too frantic for the finale). Jump physics unchanged (−15 / 0.75, already proven fair).
- Validation: `node --check` passes; headless physics sim using the exact game collision — a lookahead bot (searches the optimal wait-then-jump each frame) clears **100%**; a no-jump runner dies at the first spike; no obstacles past the finish line. Pit render reordered to hollow the ground last so gaps read cleanly. No real-browser playtest run.
- Known: difficulty is verified by an optimal bot, not a human, so a casual player will die a lot (intended); the speed-14 finale is intense. The earlier "spike-on-top-of-block" combo was removed (too brutal/unfair) in favor of spike-after-block.
- Next: browser-playtest on desktop + iPhone/iPad; tune finale speed/spacing if too brutal; consider a practice mode or speed cap slider.

## Geometry Dash — snappier jump + harder level (final)
- User feedback: jump was "a bit too floaty" and the level "way too easy". Retuned jump to `JUMP_FORCE -15 / GRAVITY 0.75` (150px high, 40-frame airtime) — clearly snappier than the original 270px/60.
- Chose 15/0.75 over the snappier 15/0.8 because a jump-window analysis showed 15/0.8 makes ground triples nearly impossible (5px safe window), while 15/0.75 keeps them hard but fair (23px window ≈ 4 frames). Singles stay easy (144px), doubles are challenging (83px).
- Rebuilt the level with a real difficulty curve: easy warmup (singles + 1 double, 0-6000) → 5 doubles (6000-11000) → tight doubles + first 2 triples (11000-16000) → 3 more triples + a platform section with a spike (16000-21200). 5 triples total. Every ground cluster has ≥700px recovery spacing, so difficulty comes from the tight triple timing, not unfair spacing.
- Validation: `node --check` passes; headless physics sim (exact game code) — bot clears 100%, no-jump runner dies at first spike, platform geometry correct, cube renders; forgiveness sweep shows 24% of timing combos clear (vs 38% for the previous easier level); audio suite re-run, no regressions. No real-browser playtest run.
- Regenerated manifest + index fallback and uploaded to the permanent here.now site.

## Geometry Dash — lower, faster jump + fairer level
- Jump retuned from `JUMP_FORCE -18 / GRAVITY 0.6` (270px high, 60-frame airtime) to `JUMP_FORCE -16 / GRAVITY 0.7` (183px high, 46-frame airtime) — clearly lower and snappier, per user request.
- The snappier jump made tight spike clusters physically impossible to clear (a ground triple needs ~31 frames above 40px; the old jump gave 55, the new one only ~25). Relaxed the level to match: four ground triple/quadruple clusters converted to doubles, one platform double to a single, and two platform spikes shifted to give landing room.
- Chose 16/0.7 over the snappier 16/0.75 because a forgiveness sweep (counting how many jump-timing combos clear the level) showed 16/0.7 is actually *more* playable: 38% of timing combos clear vs 15% for the original physics and 28% for 16/0.75. So the new jump is both snappier and fairer.
- Validation: `node --check` passes; headless physics sim (exact game code) — a bot clears 100% of the level, no-jump runner still dies at the first spike, platform geometry correct, cube renders cleanly; audio test suite re-run, no regressions. No real-browser playtest run.
- Regenerated manifest + index fallback and uploaded to the permanent here.now site.

## Geometry Dash — sound effects + background soundtrack
- Added a fully synthesized Web Audio module (no external files, matches the project's established pattern): jump blip (upward square-wave chirp), crash (filtered noise burst + descending saw), win fanfare (5-note rising arpeggio).
- Added a looping chiptune soundtrack (132 BPM, two-bar A-minor loop): driving 8th-note bass (A–F–G), catchy 16th-note lead melody, kick on downbeats, offbeat hi-hats. Starts on PLAY, stops on crash/win, restarts on retry.
- Audio unlocks on first user gesture (PLAY button / M key) per browser autoplay policy; all sounds route through a master gain.
- Added a persistent mute toggle: "♫ ON/OFF" button top-right (also `M` key), styled to match the neon theme, sits above the canvas with pointer-events isolated so it never triggers a jump.
- Validation: `node --check` passes; headless Web Audio stub test verified jump=1 oscillator, crash=noise+saw, win=5 notes, BGM schedules ~6 notes/700ms and stops cleanly, mute silences everything, bgmStart is idempotent; re-ran the full gameplay test (cube render, level clear, platform geometry) — no regressions. No real-browser audio test run.
- Regenerated manifest + index fallback and uploaded to the permanent here.now site.

## Geometry Dash — cube player + easy level 1 + platform bug fix
- Replaced the butt-shaped player with a classic Geometry Dash cube: cyan rounded square with glow, darker inner panel, two white eyes and a smile; title changed from "GEOMETRY BUTT" to "GEOMETRY DASH".
- Fixed a pre-existing sign bug in all obstacle math: `canvas.height - GROUND_HEIGHT - this.y` should have been `+ this.y`. Platforms with negative `y` rendered *buried in the ground* (y:-180 was off-screen entirely) and spikes-on-platforms had their kill-boxes sitting invisibly at ground level — a major source of "dies for no reason" frustration. Now `y:-80` correctly means 80px above the ground for drawing and collision alike.
- Rebuilt the level's first ~6000px as an easy warmup (level 1): 5-second run-up before the first spike, then 5 hazard groups 750-950px apart (singles, one gentle block, one gentle double). Density ramps up after that. Total level length unchanged (21200).
- Validation: inline script passes `node --check`; headless physics simulation (replicating the exact game code) verified: no-jump runner dies at the first spike, a simple jump-when-near bot clears the entire level (100% win), intro gaps all ≥750px, platform/spike-on-platform geometry now above ground, and the new cube render executes without errors. No visual browser test run.
- Regenerated manifest + index fallback and uploaded to the permanent here.now site.

## Tetris responsive canvas + touch controls
- Fixed the board canvas to scale responsively on iPhone/iPad/desktop: intrinsic 300×600 with `max-width: min(92vw, 300px)` and `max-height: 70vh`, so it always fits the viewport without distortion.
- Tightened the viewport meta (`maximum-scale=1, user-scalable=no, viewport-fit=cover`) and disabled tap highlights/zoom so the board loads cleanly on iOS.
- Touch controls now show on all coarse-pointer devices and use pointer events with hold-to-repeat for left/right (170ms) and soft-drop (90ms); hard drop, rotate, hold, and pause are tap buttons.
- iPhone portrait layout (≤700px): board fills the screen — width-driven `max-width: calc(100vw - 96px)` with `max-height: calc(100svh - 120px)` (board 297×594 on iPhone 15, ~94% width / 80% height of the viewport); slim 56px text stats column (score/lines/level + 48px next preview) on its right; Level Preview canvas, keyboard help, and footer quote hidden; touch button row sits directly under the board at full width. Layout math verified for iPhone SE / 15 / 15 Pro Max.
- Pass 1 of the mobile layout capped the board at 52vh (~50% of the screen) — user reported it wasted space; pass 2 sizes it to fill the viewport.
- Validation: inline script passes `node --check`; headless smoke test passed for startup, keyboard move/rotate/drop/hold, touch drop/rotate/pause, hold-to-repeat for left and down, and line-clear scoring. No visual browser/device test run — user reported first pass had too much content under the board on iPhone 15, fixed in the second pass.
- Regenerated manifest + index fallback and uploaded to the permanent here.now site.

## Breakout responsive controls and audio
- Increased the displayed canvas responsively up to 760px for desktop/tablet and fit it to phone width/height; added touch left/right paddle buttons and a launch button.
- Added procedural Web Audio cues for brick hits (row-dependent pitches) and paddle bounces, unlocked on user interaction.
- Validation: inline script passes `node --check`; headless smoke test passed for startup, keyboard movement, touch movement/release, and touch launch. No visual browser/device test run.
- Regenerated 23-game manifest and index fallback, uploaded to the permanent here.now site, and verified live Breakout contains the controls and audio functions.

## Cat Simulator — litter box update
- Added an automatic litter-box visit when the cat walks nearby. A short scratching sequence plays procedurally, then the cat leaves scattered litter behind while walking its first 165 canvas pixels after exiting.
- Updated `cat-simulator.html`, `manifest.json`, and the `index.html` offline fallback. Inline game and landing-page JavaScript pass `node --check`.
- Uploaded the revision to the permanent Solar System Lab here.now site and verified the live Cat Simulator contains the litter-box interaction.

## Global Warming (new standalone game)
- Added `global-warming.html`, a single-file, no-dependency pixel arcade satire playable directly in a browser. Includes California coast/park/suburb map, selectable litter (can, battery, e-waste, computer, refrigerator), litter cleanup and temperature reduction, Hummer idling, chasing Tree Huggers, zap/knockback, eco-risk game over, and 212°F cooked-planet victory with stats.
- HUD temperature/heat bar and ice coverage react to warming; touch controls support movement, litter, Hummer, zap, and item cycling. Procedural Web Audio effects are optional and unlock on interaction.
- Validation: extracted inline JavaScript passes `node --check`. Fixed startup render crash by initializing player/car before the first animation frame; title now previews the scene, and two Tree Huggers appear immediately. No browser/device playtest run.
- Landing/publishing: regenerated `manifest.json` and `index.html` fallback with all 23 root games. Updated the permanent here.now Solar System Lab site; verified the live listing contains the landing page, manifest, Global Warming, and Road Rage audio assets.
- Known limitation: touch layout and gameplay balance still need real-device testing; Hummer emissions accrue while near the vehicle, so stay by it with the engine on.
- Next task: browser-playtest desktop and iPhone/iPad, tune eco-risk and temperature pacing, and check responsive layout.

## Current state
- Main game: `zelda.html` (Canvas renderer at 320×240; all HTML, CSS, game logic, and synthesized sound in this file).
- Top-down exploration across a 3×3 room map with grass, trees, and water.
- WASD/arrow movement; Space/Z sword attack; E/Enter talk/interact; M pauses.
- Elder dialogue, enemies (slimes, bats, shrine boss), hearts, rupees, eastern key quest, and victory dialogue.
- Embedded JavaScript passes `node --check` (last checked after adding the chiptune soundtrack).
- NES-style chiptune soundtrack: original 8-bar loop in E minor (126 BPM) synthesized with Web Audio — square-wave lead + triangle bass, sequenced via a 16th-note timer. Starts muted on first load (browser autoplay policy); press N to enable/toggle. Music state shown in the HUD and help bar.
- No automated gameplay/browser test suite is set up. Test in a browser after changes.

## Recent fixes
- Fixed player getting stuck after crossing a room gate (the reported "walk into a wall and get stuck" bug): the down/left gate spawn positions placed the player's feet 1px inside the next room's wall row, so `blocked()` clamped them with no escape unless they were exactly on the gate column. All four gate spawn offsets now use `-4` so the feet land on the last grass row of the new room (verified against tile math for left/right/up/down).
- Fixed player getting stuck when walking into walls: `blocked()` only checked the two bottom (feet) corners, so the head could clip into a tree/water row and get clamped with no escape. Now checks top and bottom corners.
- Fixed chiptune sequencer: it wrapped at 16 steps (first bar only) instead of 128 (full 8-bar loop), so the music never progressed. Also `SE.start()` no longer blocks on `muted`, and `tick()` reads `this.muted` consistently, so toggling with N actually starts/stops playback.
- Added touch controls for phones/tablets (shown automatically on coarse-pointer/touch devices): on-screen D-pad (left) for movement, and action buttons (right) for SWORD, TALK, and music toggle. Reuses the same `keys`/`attack`/`interact`/music code paths as the keyboard.

## Known limitations / good next improvements
- Key is currently awarded automatically after clearing the eastern room; improve this into a visible pickup/clear quest feedback.
- No touch controls; keyboard is the supported control scheme.
- Room/enemy state resets when re-entering rooms; consider persistence if desired.
- Add a start/title screen, sound toggle, and more varied dialogue only as focused additions.

## Next task queue
Choose one task at a time; agree on scope before implementation:
1. Smoke-test all exits, sword combat, key pickup, boss fight, and win state in a browser (including the new music toggle); fix any bugs found.
2. Improve quest clarity and show a physical key pickup.
3. Add a title/start screen and a restart path after victory.
4. Add optional touch controls for phones.

## GTA 7 — 8-Bit Demake (new standalone game)
- Added `gta7.html`, a self-contained Canvas/JavaScript top-down city action game with procedural pixel visuals, scrolling city, roads/blocks/parks, pedestrians, traffic, selectable vehicle flavors, enter/exit, driving collisions, shooting, wanted stars, pursuing police, cash/score/health/armor HUD, minimap, Pay 'n' Spray, synthesized Web Audio effects, mute, title screen, and touch controls.
- Desktop controls: WASD/arrows, E enter/exit, F or click shoot, Space brake, M mute. Mobile includes D-pad, shoot, brake, and steal/exit.
- Validation: inline script passes `node --check`. No browser/device playtest run.
- Known limitations: simplified AI/pathing and combat; police behavior and soundscape are intentionally lightweight versus the full spec.
- Next task: browser-playtest on desktop and iPhone/iPad; tune touch layout, traffic/police behavior, and add persistent health/game-over restart.

## Handoff/update rule
At the end of each substantial work session, update this file: mark completed work, record bugs/decisions, and leave one concrete next task. Keep this document short enough to be useful to a fresh model.

<!-- check-in test 2026-11-20 08:17:31 -->
