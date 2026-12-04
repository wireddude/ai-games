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

## Chunk 2 — cheap perf & camera  ⬜ TODO (session 2)
- [ ] #2 `updateHUD()` writes DOM every frame → cache last values per field, write only on change;
      compute `headingDeg()` once per frame and reuse for `api`.
- [ ] #4 Auto-downgrade fires once (`dropped` flag) → rolling FPS average, re-arm after each
      downgrade (re-evaluate every ~5 s).
- [ ] #5 Camera near/far 0.28/9000 → 0.5/6500 (fog hides past 3400 anyway).
- Notes: all small, single-file edits; low regression risk. Test: HUD still updates live, quality
  downgrade still triggers on a slow device, no z-fighting on buildings/runway.

## Chunk 3 — heavy perf  ⬜ TODO (session 3, the big one)
- [ ] #1 `terrainHeight()` hot path → bake a startup grid (e.g. 256×256 over the 5400×5400 world,
      height + land flag), bilinear sample; keep exact function for build-time & landing checks.
      Callers per frame: camera floor, blob, contrails, debris, enemies, traffic, landing.
- [ ] #3 Ocean shader finite-differences `wave()` 4× per fragment → analytic derivatives from the
      same sin/cos terms (⅓ the trig).
- Notes: verify terrain looks identical (no seams/colour banding), waves still animate, enemies/
  traffic/clamp to correct heights. Test on the med preset and mobile if possible.

## Chunk 4 (optional) — quality rebuild hitch  ⬜ TODO (session 4, only if #12 still felt)
- [ ] #12 `setQuality()` rebuilds env synchronously → chunk the build across frames or show a
      "REBUILDING…" toast; maybe defer until after Chunk 3 (heightmap may already hide the cost).

## Browser test checklist (run after each chunk)
1. Open `skyfusion-v2.html`, FLY, confirm HUD numbers update and throttle bars move.
2. Fly through a building/bridge → crash message appears (scenery collision still works).
3. Fire at ground/buildings → shots disappear on impact, not through them.
4. Toggle traffic (H key and button), pause (P/Esc), switch plane (Q) twice — no visual break,
   no console errors.
5. Switch tab / background the window → game pauses.
6. Loop/roll maneuvers still complete and return to level flight.