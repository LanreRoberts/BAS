# Testing instructions — G-BAS-001

Because this build was authored without a Godot engine present, **you are the
first validation pass.** Please run these checks on first open and note results.

## 1. Open & import
- [ ] Open `project.godot` in Godot 4.3+.
- [ ] Confirm both `.glb` files import without errors (Output/Errors dock).
- [ ] No script parse errors reported for any file in `src/`.

## 2. Scene composition (press F5)
- [ ] Both fighters appear, standing on the sand (feet grounded, not floating,
      not sunk into the terrain).
- [ ] Fighters face each other.
- [ ] Both fighters are roughly the same height.
- [ ] Textures are present on both fighters (not untextured/grey).
- [ ] The desert reads as an open location: dunes, rocks, distant mountains,
      haze — not an enclosed box.

## 3. Camera
- [ ] Side-on view with both fighters framed and clearly visible.
- [ ] No uncontrolled rotation or spinning.
- [ ] Opening frame is stable (no first-frame lurch).

## 4. HUD
- [ ] BAS branding visible, centered top.
- [ ] Two name plates + health bars (left/right), round timer counting down.
- [ ] MOVE / ATK / DEF controls visible but non-responsive (by design).
- [ ] Pause works (❚❚ button, or P / Esc) — scene freezes, overlay shows.
- [ ] Restart works (pause menu button, or R) — scene reloads.

## 5. Platform sanity
- [ ] Runs in the editor on desktop.
- [ ] Landscape orientation.
- [ ] (Optional, if ready) one-off export to Android to confirm it launches —
      expect heavy load/memory from the unoptimized meshes; this is known.

## What NOT to test here
Combat, movement, hit detection, AI, animation blending, scoring, networking —
none exist in this build.

## Report back
Note anything that fails above, plus any console warnings/errors verbatim, and
the next build can address them. Most likely first-open issues to watch for:
long `.glb` import time, mesh orientation (if a model faces away, flip
`model_faces_back` on that fighter in `BenchmarkRoot.gd`), and shadow cost.
