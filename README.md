# Punta e Clicca

Minimal Godot 4 point-and-click starter (Monkey Island-like) with a small custom skeleton and no runtime addons.

## Requirements

- [Godot 4.3 (stable)](https://godotengine.org/download/archive/4.3-stable/) (4.3.x recommended)

## Run locally

1. Open Godot 4.3.
2. Import/open this folder (`project.godot`).
3. Press **F5** (or the Play button). The main scene is `scenes/ui/main_menu.tscn`.

## Controls

- **Left click**: Interact / confirm
- **Right click**: Examine (placeholder)
- **Esc**: Cancel / back (UI)

## Export (Linux)

The project includes a `Linux` export preset (`export_presets.cfg`) that outputs:

- `build/linux/punta-e-clicca.x86_64`

To export locally from the command line (with export templates installed):

```bash
mkdir -p build/linux
godot --headless --export-release "Linux" "build/linux/punta-e-clicca.x86_64"
```

## CI

GitHub Actions workflow: `.github/workflows/export-linux.yml`.

On pushes/PRs it:
- sets up Godot 4.3 with export templates
- imports project assets
- exports the Linux (x86_64) release build
- uploads `build/linux/` as a workflow artifact
