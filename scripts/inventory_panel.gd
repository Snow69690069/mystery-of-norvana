extends "res://scripts/themed_panel.gd"
## Inventory overlay: item grid with counts, Use button for food.
## Opened in game (I / Tab / touch sword button); game is paused
## while open, this panel runs PROCESS_MODE_ALWAYS via the base.

const ICONS := "res://assets/tiny_swords_free/UI Elements/UI Elements/Icons/"

const ITEMS: Array = [
	{"id": "meat", "name": "Roast Meat", "icon": "Icon_04.png",
		"desc": "Heals 50 HP", "usable": true},
	{"id": "coin", "name": "Gold Coin", "icon": "Icon_03.png",
		"desc": "Monster loot", "usable": false},
	{"id": "sword", "name": "Knight Sword", "icon": "Icon_05.png",
		"desc": "Your weapon", "usable": false},
	{"id": "shield", "name": "Knight Shield", "icon": "Icon_06.png",
		"desc": "Your shield", "usable": false},
	{"id": "wood", "name": "Wood", "icon": "Icon_02.png",
		"desc": "Crafting material", "usable": false},
]

var _count_labels: Dictionary = {}
var _hp_label: Label
var _use_button: Button


func _init() -> void:
	panel_title = "Inventory"


func _unhandled_input(event: InputEvent) -> void:
	# Game is paused while open; this panel runs ALWAYS, so it
	# handles closing itself (game_scene cannot receive input).
	if event.is_action_pressed("inventory") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		close_panel()


func _build_content(vbox: VBoxContainer) -> void:
	_hp_label = make_label("", 46)
	vbox.add_child(_hp_label)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 24)
	vbox.add_child(grid)

	for item: Dictionary in ITEMS:
		grid.add_child(_make_slot(item))

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_use_button = make_button("Use Meat")
	_use_button.pressed.connect(_on_use_meat)
	actions.add_child(_use_button)
	vbox.add_child(actions)
	_refresh()


func _make_slot(item: Dictionary) -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(300, 360)
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 0.97, 0.88, 0.55)
	style.border_color = INK_SOFT
	style.set_border_width_all(4)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(18)
	slot.add_theme_stylebox_override("panel", style)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	slot.add_child(box)

	var icon := TextureRect.new()
	icon.texture = tex(ICONS + str(item["icon"]))
	icon.custom_minimum_size = Vector2(128, 128)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(icon)

	box.add_child(make_label(str(item["name"]), 40))
	var count := make_label("x0", 44)
	box.add_child(count)
	_count_labels[str(item["id"])] = count
	box.add_child(make_label(str(item["desc"]), 32, INK_SOFT))
	return slot


func _player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _refresh() -> void:
	for id: String in _count_labels:
		(_count_labels[id] as Label).text = "x%d" % PlayerData.get_item_count(id)
	var player := _player()
	if player != null and "hitpoints" in player:
		_hp_label.text = "HP  %d / %d" % [int(player.hitpoints),
			int(player.max_hitpoints)]
	else:
		_hp_label.text = "HP  -"
	if _use_button != null:
		_use_button.disabled = PlayerData.get_item_count("meat") <= 0


func _on_use_meat() -> void:
	var player := _player()
	if player == null or not player.has_method("heal"):
		return
	if int(player.hitpoints) >= int(player.max_hitpoints):
		return
	if PlayerData.use_item("meat"):
		player.heal(50)
		AudioManager.play_click()
		_refresh()
