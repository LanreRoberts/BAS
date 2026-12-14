# Known limitations — G-BAS-001

Stated plainly, per the project's "distinguish completed from untested/proposed"
rule. Nothing below is hidden behind optimistic language.

## Not verified by the build author
- **The project has not been opened or run in Godot by whoever generated this
  build** (it was authored in an environment without the Godot engine). Code
  targets Godot 4.3+ and standard APIs, but **first open in Godot is the real
  validation step.** Treat any "works" claim as *expected*, not *confirmed*,
  until you run it.
- **No frame rate / performance has been measured** on any device. Do not quote
  an FPS number for this build.

## Assets
- **No rig, no skeleton, no animation** exists in the supplied meshes. Character
  animation is therefore impossible in this build. The idle "breathing" is a
  non-skeletal whole-mesh transform sway, labeled as a placeholder.
- **The two on-screen meshes are now the optimized 60k-triangle versions**
  (inside the 30–80k mobile budget). Decimation preserved textures/UVs/material;
  mild faceting on faces and hair is the expected cost of ~25× reduction. The
  original ~1.5M-tri masters are preserved outside this project.
- Two supplied fighters carry textures (Battleworn/Justice, Crimson); the other
  two supplied Sentinels are untextured (clay) and are not used in this scene.
- **Identity mapping (see `docs/FIGHTER_ROSTER.md`):** Fighter A is **Justice
  Hale** (Battleworn mesh — confirmed visual match to the supplied reference).
  Fighter B (Crimson Sentinel) and the Shadow Sentinel match **none** of the six
  named references and remain unassigned. The other five named fighters (Vesh,
  Ren, Fundi, Raam, Kai) have reference art but **no mesh yet**.
- **Kai gender:** the supplied reference depicts Kai as female, but the bible
  says this must be confirmed separately and not fixed from art alone — so it is
  recorded as an observation, not applied as canon.

## Gameplay / systems (out of scope, absent by design)
- No combat, hit detection, stamina, or match-result logic.
- Health bars and the round timer are **display-only** placeholders.
- MOVE / ATK / DEF controls are inactive placeholders.
- No AI, no multiplayer, no backend, no save, no monetization, no account system.

## Technical caveats to check on first open
- `.glb` import time on first open may be long due to file size.
- The procedural terrain is a 120×120 grid; fine on desktop, should be fine on
  mid-range Android, but is **untested on-device**.
- Dust uses `CPUParticles3D` for compatibility; swap to `GPUParticles3D` only
  after on-device testing.
- Orientation is locked to landscape in code on mobile/web targets; on desktop
  it is windowed landscape.
- Shadows: one real-time directional light with 2 splits. If a target device
  struggles, reduce `directional_shadow_max_distance` or disable shadows.
