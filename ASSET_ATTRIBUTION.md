# Asset attribution — G-BAS-001

## Character meshes (as bundled: OPTIMIZED 60k versions)
- `assets/characters/battleworn.glb` — **identity: Justice Hale**
  - Source upload: `Battleworn Sentinel_Meshy_AI_2026-12-14_25b325.glb` (Meshy AI).
  - Restored from split uploads via `tools/Reassemble_Meshy_Models.py` (SHA-256
    verified), then **decimated 1,575,154 → 60,000 triangles** with
    UV-preserving quadric decimation (fast-simplification + pygltflib).
  - Textured (1 material, 3 image maps), UVs preserved. ~14 MB.
  - Confirmed visual match to `Justice_Hale.png`.
- `assets/characters/crimson.glb` — **identity: unassigned (Crimson Sentinel)**
  - Source upload: `Crimson Sentinel_Meshy_AI_2026-12-14_c7b16a.glb` (Meshy AI).
  - Restored (SHA-256 verified), then **decimated 1,505,540 → 59,999 triangles**
    (same method). Textured (1 material, 3 maps), UVs preserved. ~11.5 MB.
  - Matches none of the six named-fighter references; used as benchmark opponent.

## Character reference art (2D, not models)
- `assets/reference/fighters/*.png` — six canonical third-generation character
  references from `BAS_Named_Fighters.zip`: Justice Hale, Vesh, Ren Saito,
  Fundi Adebayo, Raam, Kai. Concept art only; excluded from Godot import.

### Other supplied meshes (NOT bundled in this two-fighter scene)
- `Shadow Sentinel_Meshy_AI_2026-12-12_09a2e1.glb` — ~1,305,952 tris, untextured.
- `Battleworn Sentinel_Meshy_AI_2026-12-14_9541c7.glb` — ~1,575,154 tris,
  untextured (appears to be a processed/clay variant of the Battleworn base).

## Reference art
- `justice_hale_battle_worn_tactical_hero.png` — 2D concept art, canonical front
  view of Justice Hale. Not a 3D asset. Not redistributed inside this project.

## Rights / licensing
- Meshy-generated assets: confirm commercial-use rights under the generating
  account's plan before any release. Original master GLBs are preserved
  unmodified; only renamed copies are bundled here.

## Tooling used to prepare this build
- `tools/Reassemble_Meshy_Models.py` (supplied) — reassembled split uploads.
- three.js r0.160.0 (npm) — used only to render preview screenshots **outside**
  this project; it is NOT a dependency of the Godot project.
