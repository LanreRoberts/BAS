# Changelog — G-BAS-001

## G-BAS-001 — rev E (shared skeleton + idle/walk for both)
Date: 2026-12-14

Changed
- **Both fighters now share ONE in-house 19-bone skeleton**, rigged by the same
  Blender pipeline (`build_fighter.py`). Crimson moved off the Mixamo rig onto
  the shared skeleton so a single animation set drives both fighters — the basis
  a fighting game needs.
- Each fighter now carries **two shared clips: `idle` and `walk`** (rotation-only,
  so the same animation applies regardless of each fighter's proportions).

Verified
- Run in **Godot 4.3**: both fighters load rigged and **both play the idle** —
  sampled frames show Justice ~2,850 and Crimson ~2,360 changed pixels (both
  deform). Walk cycle sanity-checked in Blender (clean alternating stride). No
  script/runtime errors.

Honest status
- The shared skeleton is a **custom layout** (not Mixamo's). That's fine and even
  preferable here — one rig, one animation set, authored and verified in-house.
- Weights remain good for idle/walk/moderate motion; **hard combat poses stretch**
  at shoulders/cloth — a weight-paint polish pass later.
- `walk` is in-place (no root motion) — locomotion wiring comes with movement
  input (G-BAS-002).

## G-BAS-001 — rev D (rigging: Justice, in-house)
Date: 2026-12-14

Added
- **Justice Hale is now RIGGED and has a looping idle animation.** Mixamo could
  not auto-rig his mesh (shard-heavy geometry + bulky gear + neck scarf defeat
  its auto-skinner). Rigged instead with **headless Blender inside the build
  pipeline**: a 19-bone skeleton auto-placed from the mesh, custom distance-based
  skin weights, and a hand-authored breathing idle. Bundled as
  `assets/characters/justice_rigged.glb`; Fighter A now uses `RiggedFighter`.

Verified
- Run in **Godot 4.3** (Compatibility renderer, virtual display): Justice loads
  rigged, and the idle animation **actually plays** — two frames sampled ~1.6s
  apart differ by ~2,860 pixels (the mesh deforms frame to frame). Both fighters
  stand grounded and facing; no script/runtime errors.

Honest status
- Justice's rig uses a **custom skeleton** (Hips/Spine/Chest/arms/legs), NOT the
  Mixamo bone layout Crimson uses. The two fighters therefore don't yet share an
  animation set — unifying skeletons (or retargeting) is a later task before
  shared combat moves.
- Weights are good for idle and moderate motion; **extreme combat poses may
  stretch** at the shoulders and on the cloth (cape/scarf). Fine for the
  benchmark; a weight-painting polish pass improves it later.
- **Crimson still needs its animation clip** (its rigged file is bind-pose only).
  Send an Idle/Walk from Mixamo "With Skin" and it animates too.

## G-BAS-001 — rev C (rigging: Crimson)
Date: 2026-12-14

Added
- **Crimson Sentinel is now RIGGED.** Mixamo auto-rig (28-bone humanoid
  skeleton, skinned) converted FBX → glTF and bundled as
  `assets/characters/crimson_rigged.glb`.
- `src/characters/RiggedFighter.gd` — loads a rigged glTF, auto-scales/grounds/
  faces like the static fighter, finds the `AnimationPlayer`, and loops an
  animation clip if one exists (prefers a clip whose name contains "idle").
- `BenchmarkRoot` now spawns Fighter B via `RiggedFighter` (`FIGHTER_B_RIGGED`).

Verified
- Imported and run in **Godot 4.3** (Compatibility renderer, virtual display):
  the rigged fighter loads with its skeleton, the AnimationPlayer runs, both
  fighters stand grounded and facing off, no script/runtime errors. Proof frame
  included.

Honest status
- The supplied Mixamo file is the **rigged character in a single resting pose —
  it contains NO animation clip** (one keyframe). So Crimson currently holds his
  rigged pose; he does not yet move. Drop in an Idle/Walk clip and he animates.
- **Justice Hale is still static** (not yet rigged).
- Loose cloth (Crimson's cape/sash) is weighted to the torso and will move
  stiffly once animated — expected from auto-rigging.

## G-BAS-001 — rev B hotfix 2 (black-screen fix)
Date: 2026-12-14

Fixed (this is why you saw a black screen / no fighters)
- The project defaulted to the **Mobile (Vulkan)** renderer. On machines whose
  GPU/driver path doesn't render it, the result is a black viewport with no
  fighters. Switched the default to the **Compatibility (OpenGL/GLES3)**
  renderer — verified to render the full scene — which is also the most broadly
  compatible choice for Android, per the brief.
- Removed an invalid Godot-3 project setting (`enable_pause_aware_picking`).

Tuned (so the Compatibility renderer looks right, not washed out)
- Lower sun energy and exposure, thicker atmospheric haze, darker distant
  mountains — the horizon now reads as hazy mountains instead of white glare.

Verified
- Ran with the project's **own default renderer** (no command-line override) via
  a virtual display: both fighters render, textured and grounded, with the HUD,
  camera, and timer working. Updated proof frame included.

If your GPU supports Vulkan and you want the richer Forward+/Mobile look, you can
switch Project Settings → Rendering → Renderer back to "mobile" or "forward_plus"
— but Compatibility is the safe default for this benchmark.

## G-BAS-001 — rev B hotfix
Date: 2026-12-14

Fixed (this is why rev B "didn't work" in Godot)
- **Parse error in `FighterStatic.gd`**: `:=` type inference was used on values
  derived from an untyped array element, which Godot cannot infer — the script
  failed to compile, and because `BenchmarkRoot` depends on it the whole scene
  failed to load. Fixed by typing `_all_mesh_instances()` as
  `Array[MeshInstance3D]` and giving the AABB locals explicit types.
- AABB now read from the **mesh resource** (`mesh.get_aabb()`) instead of
  `VisualInstance3D.get_aabb()` — renderer-independent and cleaner.

Verified
- Imported AND run in **Godot 4.3 stable** (headless import clean; scene run via
  the OpenGL/Compatibility backend under a virtual display) — no script/parse
  errors, both fighters load textured and grounded, HUD/camera/timer work.
  A real Godot-rendered frame is included as proof.

Improved
- Rocks changed from cube `BoxMesh` to squashed low-poly `SphereMesh` boulders
  (random tumble/scale) — removes the primitive-cube look.

Note on appearance
- The proof screenshot uses the software OpenGL Compatibility renderer (no GPU
  in the build environment), so lighting/tonemapping looks flatter and the
  distant mountains can over-brighten. The project ships on the **Mobile
  (Vulkan)** renderer with Filmic tonemapping, which matches the richer look of
  the standalone character renders.

## G-BAS-001 — rev B (additive update)
Date: 2026-12-14

Changed
- Swapped both on-screen fighters to the **optimized 60k-triangle meshes**
  (down from ~1.5M each). Project mesh payload ~111 MB → ~25 MB. Textures,
  material, and UVs preserved (UV-replay decimation). See KNOWN_LIMITATIONS.
- Named Fighter A **"JUSTICE HALE"** — the Battleworn Sentinel mesh is a
  confirmed visual match to the supplied `Justice_Hale.png` reference. Fighter B
  remains the unassigned **Crimson Sentinel** benchmark opponent.

Added
- `assets/reference/fighters/` — the six canonical third-generation character
  reference images from `BAS_Named_Fighters.zip` (Justice Hale, Vesh, Ren Saito,
  Fundi Adebayo, Raam, Kai). Excluded from Godot import via `.gdignore`.
- `docs/FIGHTER_ROSTER.md` — roster, mesh↔identity mapping, and canon flags.

Honesty notes for this rev
- Only Justice Hale maps to an existing mesh; the other five named fighters have
  reference art but no 3D model yet.
- Kai is depicted female in the reference art, but per the bible this is NOT
  canonized from artwork alone — recorded as an observation only.
- Still not opened/validated in Godot; still no rig/animation.

## G-BAS-001 — The Visual Foundation (initial build)
Date: 2026-12-14

Added
- Godot 4.3+ project scaffold with modular layout (`src/`, `assets/`,
  `modules/`, `resources/`, `scenes/`).
- `BenchmarkRoot.gd` orchestrator that builds the whole scene in code.
- `DesertEnvironment.gd`: procedural noise-displaced sand terrain with a flat
  arena disc, scattered rocks, distant fogged mountains, warm directional sun
  with shadows, procedural sky, atmospheric fog, and a wind-dust layer.
- `FighterStatic.gd`: runtime/imported `.glb` loader with auto-scale to a common
  height, feet-to-ground placement, horizontal centering, opponent-facing
  rotation, a non-skeletal placeholder idle sway, and a missing-asset fallback.
- `FightingCamera2p5D.gd`: side-on cinematic camera with dynamic two-fighter
  framing, separation-based auto-zoom, smooth tracking, fixed tilt, locked yaw.
- `BenchmarkHUD.gd`: BAS branding, two name plates + discreet health bars,
  round timer (display-only), inactive MOVE/ATK/DEF controls, working Pause and
  Restart; desktop keys (P/Esc pause, R restart) and touch/mouse support.
- Bundled the two textured supplied fighters as `assets/characters/battleworn.glb`
  and `assets/characters/crimson.glb`.
- Bundled `tools/Reassemble_Meshy_Models.py` (used to restore split uploads).
- Docs: README, KNOWN_LIMITATIONS, ASSET_ATTRIBUTION, TESTING.

Known at release
- Not yet opened/validated in Godot (authored without the engine present).
- Meshes are ~1.3–1.58M tris each — not mobile-optimized.
- No rig/animation in source meshes; fighters are static.
- No combat/AI/network/monetization (out of scope for this build).

Next (planned, not in this build)
- G-BAS-002: decimation/retopo to the 30–80k mobile budget; LODs; texture
  compression validation on-device.
- Movement/input pass; then core combat.
