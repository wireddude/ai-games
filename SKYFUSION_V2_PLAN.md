# SkyFusion-v2 improvement plan

Log of the code review for `skyfusion-v2.html` (reviewed Dec 2026). Work is done in chunks; each
chunk = one context window. After each chunk: test in browser, check in, start fresh, do next chunk.
Check items off as they ship. Verify JS edits with: extract the `<script type="module">` contents,
`node --check` on them (see `check_js.sh` if present, or: `awk '/<script type="module">/{f=1;next}/<\/script>/{f=0}f' skyfusion-v2.html > /tmp/sf.mjs && node --check /tmp/sf.mjs`).

## Chunk 1 — hygiene & small fixes  ✅ DONE (session 1)
- [x] #6 `selectPlane()` leaks materials → dispose non-`keep` materials on swap; marked shared
      `gearStrutMat`/`gearWheelMat` as `userData.keep` so they survive.
- [x] #7 Shots fly through terrain/buildings → added `shotHitsTerrain()`; both bullet pools now
      die on terrain/sea or scenery hit (pad 0.2).
- [x] #8 Contrail particles used shared seeded `rnd()` → now `Math.random()` (gameplay RNG untouched).
- [x] #9 Dead code: `state.invuln` init 2.4→2.6 (matches startPose); `collect()` toast ternary
      collapsed; `updateEnemies()` no longer builds the quaternion twice per enemy per frame
      (first call now only sets quaternion via `composeQ`, second `applyAttitude` keeps position fresh).
- [x] #10 `H` (traffic toggle) documented on start screen keys grid.
- [x] #11 Pause on `visibilitychange` (covers mobile tab-switch paths blur misses).
- [x] #13 Contrail `gl_PointSize` clamped to 240 to avoid fill-rate spikes on close emission.
- Status: node --check passed. Browser test checklist below.

## Chunk 2 — cheap perf & camera  ✅ DONE (session 2)
- [x] #2 `updateHUD()` DOM write caching via `setTxt`/`setStyle` helpers (value cached on the
      element as `._v` / `._prop`); `headingDeg()` computed once per frame, reused for `api.heading`.
      Hurt-flash opacity quantized to 1/50 so it caches well.
- [x] #4 Auto-downgrade: `dropped` flag replaced with `dropCheckAt` timestamp; re-arms 6 s after
      each downgrade so slow devices can step down further.
- [x] #5 Camera near/far → 0.5 / 6500.
- Status: node --check passed. Browser test checklist below.

## Chunk 3 — heavy perf  ✅ DONE (session 3)
- [x] #1 Baked heightmap: `terrainHeightExact()` (original function) runs once at startup into a
      257×257 grid (`hmH`/`hmLand`, ~0.5 MB); `terrainHeight()` is now bilinear sampling and
      `isLandFast()` nearest-node lookup. All per-frame callers (camera, blob, contrails, debris,
      enemies, traffic, landing) and build-time placement now use the fast path, so collision and
      visuals sample the identical surface. `buildTerrain()` needed no change — it calls
      `terrainHeight()`, which now matches collision exactly.
- [x] #3 Ocean fragment shader: finite-difference normals replaced with analytic derivatives of
      the same wave sum (3 cos/sin evaluations instead of 12). Vertex-shader `wave()` displacement
      untouched.
- Status: node --check passed. Browser test checklist below.

## Graphics phase

### Chunk 5 — lighting & reflections  ✅ DONE (session 4)
- [x] #1 PMREM env map baked from the sky shader (`bakeEnv()`); `scene.environment` set at
      startup and re-baked only when the day/night blend shifts >0.06. Metals/glass now reflect.
- [x] #2 Sun shadows: 1024/1024/2048 map per quality preset (`applyShadowQuality()`), tight
      ±300-unit frustum that follows the player (`sun.target`), PCF via `shadowMap.enabled`.
      Opt-out flags (`userData.noCast/noReceive`) keep sky, ocean, foam, blob, and bullet pools
      out of the shadow pass; terrain/plants/buildings/aircraft cast and receive.
- [x] #3 `glassMat` now uses `winTex` as `emissiveMap` — downtown windows light up at night
      (DAY.glassEmissive 0.45→0.06, NIGHT 1.9→1.35 so day doesn't glow).
- Status: node --check passed. Browser test: shadows under plane/buildings, reflections on the
      787 engines/glass, night-mode lit windows (T), quality switch keeps shadows working.

### Chunk 6 — building detail & terrain grain  ✅ DONE (session 5)
- [x] Removed the fake circular blob shadow (it duplicated the real shadow-map shadow — user
      spotted both showing at once).
- [x] #4 Buildings: `BUILDINGS` registry populated by city()/extraSkyline(); instanced parapet
      caps, AC boxes, water tanks, and antenna masts on every roof; setback crowns on towers
      h>55; procedural 256² facade normal map on glass/sand/white materials.
- [x] #6 Terrain grain: 512² canvas mottle texture as `map` on the terrain material (UVs added
      to the terrain geometry), multiplied with vertex colors; `userData.keep` so quality
      rebuilds don't dispose it.
- Status: node --check passed. Browser test: rooflines no longer bare rectangles, facades catch
  light unevenly, terrain has grain not flat wash, no double plane shadow.

### Chunk 7 — airport & waves  ✅ DONE (session 6)
- [x] #5 Airport: three arched hangars (with end caps, doors, collision), two jet bridges with
      support legs, PAPI light bank (2 white/2 red, night-brightened via lampMats), 14 instanced
      approach lights out over the water, and three canvas-textured taxiway centerline strips.
- [x] #7 Waves: amplitudes 0.5/0.36/0.18 → 1.25/0.85/0.5 plus a 4th chop term (0.25); analytic
      normals updated to match; whitecap foam via smoothstep on combined crest height.
- Status: node --check passed. Browser test: hangars solid (crash message works), waves read
      bigger with whitecaps, approach/PAPI lights glow at night, taxiway lines visible.

### Chunk 9 — building realism  ✅ DONE (session 7)
- [x] New `facadeTextureSet()`: 256×512 canvas window grids (frames, mullions, sills, brick
      courses) PLUS a matching Sobel-derived normal map from the same heightfield, so windows
      read as recessed glass instead of flat print. Three sets baked: curtain wall, brick, stone.
- [x] Facade palette: glassMat (blue), tealMat, silverMat, brickMat, stoneMat — all in
      FACADE_MATS so day/night emissive animation covers every variant. Heroes assigned
      deterministically; low-rises pick from all six.
- [x] Signature silhouettes: hero #1 tapered (30% setback to top), hero #3 twisted (0.55 rad).
      `taperedBox()` keeps per-face UVs so textures still map cleanly; BUILDINGS entries carry
      `topScale` so rooftop furniture/crowns sit on the narrowed top.
- [x] Stone podium bases (h > 50) ground the towers and hide terrain intersection.
- [x] Blinking red obstruction beacons on towers h > 80 (BLINKERS, animated in stepSim).
- [x] extraSkyline instanced mesh gets per-instance HSL tints (setColorAt) — no more flat blue wash.
- [x] Water (deferred per user): one broad sun-glitter specular lobe added (pow 7, 0.07).
- Status: node --check passed. Browser test: windows show depth/frames in sun, towers vary in
      color and silhouette, podiums at tower bases, red beacons blink at night, skyline has tint
      variety, no console errors, FPS unchanged.

### Chunk 8 — aircraft & polish  ✅ DONE (session 7)
- [x] #8 Fuselage lathe segments up: fighter 20→28, enemy 16→22, 787 22→30 (smoother silhouette,
      negligible cost). 787 engines gained a polished intake lip ring (torus), exhaust nozzle,
      and 8 chevron tabs per nacelle. Wingtip vortices: `bodyRates` tracks applied pitch/roll
      rates (decays each frame); hard maneuvering sheds short vapour wisps from BOTH tips via
      the existing contrail particle pool (short 0.55–0.9 s lives, no new draw calls).
- [x] #9 CSS vignette (`#vignette`, z-index 2, pointer-events none). Cloud puffs 128²→256² with
      six overlapping lobes + edge-fade mask (fluffier, no quad edge). Sky shader gained a soft
      horizon haze band (mixes toward hor colour within |d.y| < 0.16).
- Status: node --check passed. Browser test: fuselages smooth up close, 787 intakes have a
      shiny lip + chevrons, hard turns shed tip wisps, corners slightly darkened, clouds
      fluffier, horizon has a haze band, no console errors, FPS unchanged.

## Chunk 10 — city expansion, maneuvers, plane swap  ✅ CODE DONE (session 8)
- [x] **Maneuver over-sensitivity**: `e.repeat` guard added at top of keydown handler — OS key
      auto-repeat was firing repeated keydowns that registered as accidental double-taps →
      surprise loop/roll while holding a key to descend. Hold-loop thresholds raised:
      full-stick (>0.97) + steep attitude (>0.78) + 0.62 s hold (was 0.9/0.7/0.48 s). L key and
      loop button remain explicit.
- [x] **Aircraft feel**: speed-based FOV kick (`speedFrac² * 14`, damped rate 5) + subtle
      sinusoidal camera shake above speedFrac 0.55. Engine audio already throttle-driven.
- [x] **Mid-game plane swap**: HUD `✈ PLANE` button → `openPlanePicker()` overlay (z-index 30,
      backdrop-click closes). Q key still cycles. Toast on swap.
- [x] **City expansion**: new `cityExpansion()` IIFE —
      - 90 instanced gabled-roof houses in eastern residential band (x 620–1050), per-instance
        HSL tints, solid collision.
      - 26 mid-rise apartments/shops filling the band.
      - Street grid: 5 E-W + 5 N-S avenues downtown, 6 E-W + 7 N-S residential.
      - 64 instanced cars circulating the grid (23 routes, per-instance color, lane offset).
      - Terrain flattening gauss added for the residential band (matches downtown pattern).
      - Cars hooked into `stepSim` via `window.__sfCarUpdate`.
- [ ] Browser test: houses sit on ground (no float), cars move along streets, ✈ PLANE button
      works mid-flight, holding S/↓ no longer triggers loop, deliberate hold still loops,
      FOV opens at speed, no console errors, FPS unchanged.

## Chunk 4 (optional) — quality rebuild hitch  ⏭ SKIPPED (session 7)
- [x] #12 User confirmed no stuttering when switching quality — heightmap bake (chunk 3) already
      hides the cost. No action needed unless it's ever felt again.

## Browser test checklist (run after each chunk)
1. Open `skyfusion-v2.html`, FLY, confirm HUD numbers update and throttle bars move.
2. Fly through a building/bridge → crash message appears (scenery collision still works).
3. Fire at ground/buildings → shots disappear on impact, not through them.
4. Toggle traffic (H key and button), pause (P/Esc), switch plane (Q) twice — no visual break,
   no console errors.
5. Switch tab / background the window → game pauses.
6. Loop/roll maneuvers still complete and return to level flight.