# AGENTS.md

## Cursor Cloud specific instructions

This repository is a **single product**: "Flow Architect", a 2D point-and-click adventure game built with the **Godot Engine 4.6** (GDScript). See `DESIGN.md` for the game design. There is no package manager, backend, database, or web service — the Godot binary is the only dependency and is installed by the startup update script to `/usr/local/bin/godot`.

### Rendering (important gotcha)
The VM has **no GPU**. The project uses the Forward+ (Vulkan) renderer, so the update script installs `mesa-vulkan-drivers` (software Vulkan / lavapipe). To run anything with a window you must select the software Vulkan ICD and the existing X display:

```bash
export DISPLAY=:1
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
```

Godot will report `Using Device #0: ... llvmpipe` — this is expected. Audio falls back to a dummy driver (`ALSA ... cannot find card '0'`) because there is no sound card; this is harmless.

### Running the game
From the repo root (which contains `project.godot`):

```bash
godot --rendering-driver vulkan            # run the game (main scene = scenes/world/apartamento.tscn)
godot --editor                             # open the editor
godot --headless --editor --import         # import/generate the .godot asset cache without a window
```

First launch imports ~600 assets (takes ~45s) and populates the gitignored `.godot/` cache. Assets are re-imported automatically as needed.

### Validation / "build" / lint
There is no separate build, test, or lint tooling in this repo. Use Godot itself:
- Headless import (`godot --headless --editor --import`) is the fastest way to verify the project loads and all `.tscn`/`.gd`/asset resources are valid; a clean exit code 0 means the project is intact.
- To run and exit after N frames for smoke tests: `godot --rendering-driver vulkan --quit-after 120`.
- A harmless warning is expected: `player.tscn ... invalid UID: uid://cteowalk24sht - using text path instead` (the sprite still loads via its path).

### Gameplay / manual-testing notes
- Point-and-click: left-click the floor to walk (movement is constrained to the scene's `NavigationRegion2D`); left-click an interactable (e.g. the kitchen sink "Torneira") to interact.
- Dialogue bubbles: to **advance** a line you must click the bubble on its padding or on the "▼ clique para continuar" hint at the bottom — clicking directly on the sentence text does nothing, because the `RichTextLabel` uses `mouse_filter = STOP` and consumes the click (containers/labels use PASS/IGNORE and propagate to the bubble). This is intended behavior, not a bug.
- Clicking the apartment sink runs the intro dialogue (`data/dialogues/ep1_intro.json`) and then opens the tutorial pipe puzzle (`data/puzzles/tutorial_pia.json`).
