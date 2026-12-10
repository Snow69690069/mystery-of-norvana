extends "res://scripts/themed_panel.gd"
## About overlay: story, controls, credits. Opened from main menu.


func _init() -> void:
	panel_title = "About"


func _build_content(vbox: VBoxContainer) -> void:
	var body := VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 18)
	vbox.add_child(body)

	body.add_child(make_label("MYSTERY OF NORVANA", 64))
	body.add_child(make_label(
		"The floating isles of Norvana have fallen silent. "
		+ "Monsters roam the meadows and the old paths are lost. "
		+ "Take up your sword, defeat the creatures, grow stronger, "
		+ "and uncover the mystery of Norvana.", 42))
	body.add_child(make_heading("Controls"))
	body.add_child(make_label(
		"Move: WASD / Arrow Keys / Touch D-Pad\n"
		+ "Attack: Space / J / Red Button\n"
		+ "Inventory: I / Tab / Sword Button\n"
		+ "Pause: Esc / Menu Button", 42))
	body.add_child(make_heading("Credits"))
	body.add_child(make_label(
		"A game by SnowyBear\n"
		+ "Art: Tiny Swords asset packs\n"
		+ "Version 0.1", 42))
