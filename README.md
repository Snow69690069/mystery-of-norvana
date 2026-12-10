# MYSTERY OF NORVANA

2D top-down action RPG prototype made with Godot 4.6 (Mobile renderer).
Fight monsters, gain experience, level up (max level 5).

## Controls
- Move: WASD / Arrow keys
- Attack: Space / J
- Menu: Esc
- Inventory: I / Tab (not implemented yet)

## Project structure
- `scenes/` — all game scenes (main scene: `scenes/scene_handler.tscn`)
- `scripts/` — all game scripts (autoloads: `player_data.gd`, `level_data.gd`)
- `assets/` — art packs (`tiny_swords_free/`, `tiny_swords_update010/`), `ui/`, `fonts/`
- `resources/` — shared resources (tile sets etc.)
- `addons/` — editor plugins (godot_ai, inventory_forge)
- `docs/` — notes, including `MOVED_FILES.txt` from the 2026-12-10 path cleanup

## Opening the project
Open Godot 4.6+, Import, select this folder's `project.godot`.
First open re-imports all textures (the `.godot/` cache is not included in zips).

## Known unfinished parts
- Settings / About menu buttons do nothing yet
- Inventory button does nothing yet (Inventory Forge plugin installed, not wired up)
- Enemy/monster balancing is placeholder
