extends "res://scripts/themed_panel.gd"
## Inventory overlay, Stardew Valley style: wooden slot grid
## (6x2 = 12 slots), selected-slot highlight, item name/description
## tooltip area below, coins + HP display, Use button.
## Opened in game (I / Tab / touch bag button); game is paused
## while open, this panel runs PROCESS_MODE_ALWAYS via the base.

const ICONS := "res://assets/tiny_swords_free/UI Elements/UI Elements/Icons/"
# Downloaded Kenney pack textures (CC0) in assets/ui/kenney/.
const KENNEY := "res://assets/ui/kenney/"
const SLOT_COUNT := 12
const COLUMNS := 6

const ITEMS: Array = [
	{"id": "meat", "name": "Roast Meat", "icon": "Icon_04.png",
		"desc": "A hearty meal. Heals 50 HP.", "usable": true},
	{"id": "coin", "name": "Gold Coin", "icon": "Icon_03.png",
		"desc": "Shiny monster loot.", "usable": false},
	{"id": "sword", "name": "Knight Sword", "icon": "Icon_05.png",
		"desc": "Your trusty weapon.", "usable": false},
	{"id": "shield", "name": "Knight Shield", "icon": "Icon_06.png",
		"desc": "Your sturdy shield.", "usable": false},
	{"id": "wood", "name": "Wood", "icon": "Icon_02.png",
		"desc": "Crafting material.", "usable": false},
]

const WOOD := Color(0.80, 0.60, 0.36)
const WOOD_LIGHT := Color(0.93, 0.76, 0.50)
const WOOD_DARK := Color(0.42, 0.26, 0.12)
const GOLD := Color(1.0, 0.80, 0.20)

var _slots: Array[Button] = []
var _slot_icons: Array[TextureRect] = []
var _count_labels: Dictionary = {}
var _selected: int = 0
var _coins_label: Label
var _hp_label: Label
var _tip_name: Label
var _tip_desc: Label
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
	vbox.add_child(_make_status_bar())
	var divider := TextureRect.new()
	divider.texture = tex(KENNEY + "divider-000.png")
	divider.custom_minimum_size = Vector2(0, 24)
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_SCALE
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(divider)

	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	vbox.add_child(grid)

	for i in SLOT_COUNT:
		var item: Dictionary = ITEMS[i] if i < ITEMS.size() else {}
		grid.add_child(_make_slot(i, item))

	vbox.add_child(_make_tooltip())
	_select_slot(0)
	_refresh()


func _make_status_bar() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",
		nine_patch(KENNEY + "panel_beigeLight.png", 24.0, 14.0))
	var bar := HBoxContainer.new()
	panel.add_child(bar)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 64)

	var coin_box := HBoxContainer.new()
	coin_box.add_theme_constant_override("separation", 12)
	var coin_icon := TextureRect.new()
	coin_icon.texture = tex(ICONS + "Icon_03.png")
	coin_icon.custom_minimum_size = Vector2(56, 56)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_box.add_child(coin_icon)
	_coins_label = make_label("Coins: 0", 48)
	coin_box.add_child(_coins_label)
	bar.add_child(coin_box)

	_hp_label = make_label("HP  -", 48)
	bar.add_child(_hp_label)
	return panel


func _slot_style(selected: bool) -> StyleBox:
	# Kenney RPG Expansion inset panels: brown slot, light beige
	# when selected/hovered. nine_patch falls back to a flat style
	# if the PNG has not been uploaded/pulled yet.
	var file_name: String = "panelInset_beigeLight.png" if selected \
		else "panelInset_brown.png"
	return nine_patch(KENNEY + file_name, 20.0)


func _make_slot(index: int, item: Dictionary) -> Control:
	var slot := Button.new()
	slot.custom_minimum_size = Vector2(250, 225)
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slot.focus_mode = Control.FOCUS_NONE
	slot.pressed.connect(_select_slot.bind(index))
	_slots.append(slot)

	if item.is_empty():
		_slot_icons.append(null)
		return slot

	var icon := TextureRect.new()
	icon.texture = tex(ICONS + str(item["icon"]))
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 45
	icon.offset_top = 30
	icon.offset_right = -45
	icon.offset_bottom = -45
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	_slot_icons.append(icon)

	var count := make_label("x0", 42, Color.WHITE)
	count.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	count.offset_left = -110
	count.offset_top = -64
	count.offset_right = -14
	count.offset_bottom = -8
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.add_theme_color_override("font_outline_color", WOOD_DARK)
	count.add_theme_constant_override("outline_size", 8)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(count)
	_count_labels[str(item["id"])] = count
	return slot


func _make_tooltip() -> Control:
	var tip := PanelContainer.new()
	tip.custom_minimum_size = Vector2(0, 150)
	tip.add_theme_stylebox_override("panel",
		nine_patch(KENNEY + "panel_beige.png", 24.0, 20.0))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 32)
	tip.add_child(row)

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 4)
	_tip_name = make_label("", 54)
	texts.add_child(_tip_name)
	_tip_desc = make_label("", 38, INK_SOFT)
	texts.add_child(_tip_desc)
	row.add_child(texts)

	_use_button = make_button("Use")
	_use_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_use_button.pressed.connect(_on_use_selected)
	row.add_child(_use_button)
	return tip


func _select_slot(index: int) -> void:
	_selected = index
	for i in _slots.size():
		var slot := _slots[i]
		if i == index:
			slot.add_theme_stylebox_override("normal",
				_slot_style(true))
			slot.add_theme_stylebox_override("hover",
				_slot_style(true))
			slot.add_theme_stylebox_override("pressed",
				_slot_style(true))
		else:
			slot.add_theme_stylebox_override("normal",
				_slot_style(false))
			slot.add_theme_stylebox_override("hover",
				_slot_style(true))
			slot.add_theme_stylebox_override("pressed",
				_slot_style(true))
	AudioManager.play_click()
	_refresh_tooltip()


func _selected_item() -> Dictionary:
	if _selected < ITEMS.size():
		return ITEMS[_selected]
	return {}


func _refresh_tooltip() -> void:
	if _tip_name == null:
		return
	var item := _selected_item()
	if item.is_empty():
		_tip_name.text = "Empty Slot"
		_tip_desc.text = "Nothing here yet."
		_use_button.disabled = true
		return
	_tip_name.text = str(item["name"])
	_tip_desc.text = str(item["desc"])
	_use_button.disabled = not bool(item["usable"]) \
		or PlayerData.get_item_count(str(item["id"])) <= 0


func _player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _refresh() -> void:
	for id: String in _count_labels:
		(_count_labels[id] as Label).text = "x%d" % PlayerData.get_item_count(id)
	for i in ITEMS.size():
		var icon := _slot_icons[i]
		if icon != null:
			var has: bool = PlayerData.get_item_count(
				str(ITEMS[i]["id"])) > 0
			icon.modulate = Color.WHITE if has else Color(1, 1, 1, 0.35)
	_coins_label.text = "Coins: %d" % PlayerData.get_item_count("coin")
	var player := _player()
	if player != null and "hitpoints" in player:
		_hp_label.text = "HP  %d / %d" % [int(player.hitpoints),
			int(player.max_hitpoints)]
	else:
		_hp_label.text = "HP  -"
	_refresh_tooltip()


func _on_use_selected() -> void:
	var item := _selected_item()
	if item.is_empty() or str(item["id"]) != "meat":
		return
	var player := _player()
	if player == null or not player.has_method("heal"):
		return
	if int(player.hitpoints) >= int(player.max_hitpoints):
		return
	if PlayerData.use_item("meat"):
		player.heal(50)
		AudioManager.play_click()
		_refresh()
