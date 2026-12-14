# Fighter roster & identity mapping — G-BAS-001

Source of record: `BAS_Named_Fighters.zip` (six canonical third-generation
character reference images), cross-checked against `BAS_Master_Bible_v2.0.md`.

These are the authoritative **visual references** for the named fighters. They
are **2D concept art, not 3D models** — stored in `assets/reference/fighters/`
(kept out of the Godot importer via `assets/reference/.gdignore`).

## Canonical third-generation roster (reference art supplied)

| Fighter | Nation | Reference art | Notes from art |
|---|---|---|---|
| Justice Hale | United States of Esperica | `Justice_Hale.png` | Star-spangled scarf, eagle insignia, worn tactical gear, scarred face. |
| Vesh | Ebeshen | `Vesh.png` | Tan/olive layered gear, tan scarf, thigh knife, braided dark hair. |
| Ren Saito | Empire of Yamatai | `Ren_Saito.png` | Black tactical w/ red trim, katana, top-knot, mixed-heritage features. |
| Fundi Adebayo | Mwazilia | `Fundi_Adebayo.png` | Black + dark-red tactical, baton, bead bracelet. |
| Raam | Velkaan | `Raam.png` | Black tactical w/ deep-blue scarf, prayer beads, star pendant, knife. |
| Kai | Federation of Azania | `Kai.png` | Dark-green + gold, locs, sun pendant, thigh knife. |

## Mesh ↔ identity mapping (supplied .glb Sentinel meshes)

Only matches that are visually unambiguous are assigned. Per the project rule,
identities are **not** assigned arbitrarily.

| Supplied mesh | Assigned identity | Basis |
|---|---|---|
| Battleworn Sentinel (`battleworn.glb`) | **Justice Hale** | Exact visual match to `Justice_Hale.png` (scarf, eagle insignia, gear). |
| Crimson Sentinel (`crimson.glb`) | **Unassigned** | Sleeveless + red cape; matches none of the six named references. |
| Shadow Sentinel | **Unassigned** | Helmeted modern soldier (untextured); matches none of the six. |
| Battleworn 9541c7 | **Unassigned** | Untextured variant of the Battleworn base. |

### Consequence for this build
- The two on-screen fighters are **Justice Hale** (Battleworn mesh, optimized)
  and the **Crimson Sentinel** (unassigned benchmark opponent).
- **Five of the six named fighters** (Vesh, Ren, Fundi, Raam, Kai) have reference
  art but **no 3D mesh yet** — they cannot appear in-engine until models exist.

## Canon flags (do NOT auto-apply — creator confirmation required)
- The `Kai.png` reference depicts Kai as **female**. The bible explicitly says
  Kai's gender "must be confirmed separately" and must not be fixed from artwork
  alone. Recorded here as an observation only; **not** canonized by this build.
- No parentage, surname, or Blood-Knot relationship is inferred from any image.

## Next modeling priorities (suggested, not committed)
1. Decide Crimson/Shadow Sentinel dispositions (assign, repurpose, or retire).
2. Commission/generate meshes for the five art-only fighters, starting from the
   supplied front-view references (these are ideal single-view modeling inputs).
