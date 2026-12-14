# BLOOD AND SAND — G-BAS-001 "The Visual Foundation"

A Godot 4 visual benchmark for the BAS mobile fighting game. It stands **two
supplied 3D fighters** in a **procedural desert**, viewed through a **cinematic
2.5D side camera**, with a **minimal mobile HUD**. It is a visual/technical
foundation only — **there is no combat, AI, animation, networking, or
monetization** in this build (all out of scope per the G-BAS-001 brief).

> Honesty note, up front: this project was authored in an environment **without
> the Godot engine**, so it has **not been opened or run in Godot by the author
> of this build**. The code targets Godot 4.3+ and standard APIs, but you should
> treat first-open as the validation step. See `KNOWN_LIMITATIONS.md`.

---

## What's included (and real)

- Modular Godot project (`project.godot`, `scenes/`, `src/`, `assets/`, `modules/`).
- **Procedural desert**: noise-displaced sand dunes with a flat arena disc,
  scattered rock formations, distant fogged mountains, warm sun with shadows,
  sky + atmospheric fog, and a subtle wind-dust layer. Built in code
  (`src/environment/DesertEnvironment.gd`) — no external environment assets.
- **Two fighters** loaded from the supplied `.glb` files, auto-scaled to a
  common height, grounded (feet at y=0, no floating/clipping), centered, and
  rotated to face each other (`src/characters/FighterStatic.gd`).
- **Cinematic 2.5D camera**: side-on, frames both fighters, auto-zooms with
  their separation, smooth tracking, fixed subtle tilt, no uncontrolled rotation
  (`src/camera/FightingCamera2p5D.gd`).
- **Mobile HUD**: BAS branding, two name plates + discreet health bars, a round
  timer, a transparent directional pad and attack/defence buttons **clearly
  marked INACTIVE**, plus working Pause and Restart (`src/ui/BenchmarkHUD.gd`).

## What is deliberately NOT here

No combat, no hit detection, no character animation, no skeletal rig, no AI, no
multiplayer/backend, no monetization, no account systems, no tournament logic.
The health bars and round timer are **display-only placeholders**, not driven by
gameplay.

## The fighters are STATIC (important)

The supplied meshes contain **no skeleton and no animation data**. This build
therefore does **not** play character animation. `FighterStatic.gd` includes an
optional, clearly-labeled **non-skeletal "breathing" sway** at the node-transform
level so the scene isn't dead-still — this is a placeholder, **not** rigged
animation. Set `idle_sway_enabled = false` on a fighter for a fully static pose.

## The bundled meshes are OPTIMIZED (rev B)

Both on-screen fighters are the **optimized ~60k-triangle** versions, inside the
30–80k mobile budget (decimated from ~1.5M each, textures/UVs preserved). Mild
faceting on faces/hair is the expected cost of the reduction. The ~1.5M-tri
masters are preserved outside this project.

## Who's who (rev B)

Fighter A is **Justice Hale** — the Battleworn Sentinel mesh is a confirmed match
to the supplied `Justice_Hale.png` reference. Fighter B is the **Crimson
Sentinel**, an unassigned benchmark opponent (it matches none of the six named
fighters). The six canonical reference images live in
`assets/reference/fighters/`. Full mapping and canon flags:
`docs/FIGHTER_ROSTER.md`.

---

## How to run

1. Install **Godot 4.3 or newer** (standard build; no C#/.NET required).
2. Open Godot → **Import** → select this folder's `project.godot`.
3. On first open, Godot will **import the two `.glb` files** (this can take a
   moment given their size). Let it finish.
4. Press **F5 / Play**. The main scene is `scenes/Main.tscn`.

### Controls
- **Pause**: the ❚❚ button (top-right), or `P` / `Esc`.
- **Restart benchmark**: the Restart button in the pause menu, or `R`.
- The MOVE / ATK / DEF controls are visible but **inactive by design**.

### If a fighter doesn't appear
`FighterStatic.gd` first tries the editor-imported `.glb`; if that fails it falls
back to a runtime glTF load from `assets/characters/`. If a mesh is missing
entirely, a red placeholder capsule stands in so the scene still composes, and a
warning is printed. Confirm `assets/characters/battleworn.glb` and
`assets/characters/crimson.glb` exist.

---

## Project layout

```
project.godot
scenes/Main.tscn            # minimal root; everything is built in code
src/core/BenchmarkRoot.gd   # orchestrator
src/environment/DesertEnvironment.gd
src/characters/FighterStatic.gd
src/camera/FightingCamera2p5D.gd
src/ui/BenchmarkHUD.gd
assets/characters/*.glb     # the two supplied fighters
modules/                    # reserved: combat, animations, audio, story, tournament
resources/                  # reserved: data resources
tools/Reassemble_Meshy_Models.py
docs/                       # extra notes
```

The `modules/` folders are intentionally reserved stubs so future builds
(G-BAS-002+) slot in additively without restructuring.

See `CHANGELOG.md`, `KNOWN_LIMITATIONS.md`, `ASSET_ATTRIBUTION.md`, `TESTING.md`.
