# Working from this repo

1. Install **Godot 4.3+** (standard build).
2. Clone the repo and open `project.godot` in Godot.
3. On first open, Godot imports the `.glb` files and regenerates `.godot/`
   (git-ignored). Press F5 to run `scenes/Main.tscn`.

Renderer: the project ships on the **Compatibility (OpenGL)** renderer for broad
compatibility (this fixed an earlier black-screen on the Vulkan path). Switch to
"mobile"/"forward_plus" in Project Settings → Rendering only if your GPU supports
Vulkan and you want the richer look.

See README.md, CHANGELOG.md, KNOWN_LIMITATIONS.md, docs/FIGHTER_ROSTER.md.
