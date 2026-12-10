extends Node2D

signal levelup

@export var end_game_screen_packed: PackedScene
@export var pause_menu_packed: PackedScene
@export var buttons_packed: PackedScene

var total_enemies: int
var killed_enemies: int = 0
var active_buttons_ui: CanvasLayer = null # Add this line at the top!
var active_pause_menu: Control = null
var active_inventory: Control = null
var _points_label: Label = null
var _peace_label: Label = null

const POINT_ORB_SCRIPT := preload("res://scripts/point_orb.gd")
const HUD_FONT_PATH := "res://assets/fonts/PirataOne-Regular.ttf"

func _ready() -> void:
	var effects: Node = get_node_or_null("world_tscn/Effects")
	if effects != null:
		effects.add_to_group("effects")
	_make_points_hud()
	var enemy_array: Array = get_tree().get_nodes_in_group("enemies")
	total_enemies = enemy_array.size()
	print("works total number of enemy: ", total_enemies)
	if total_enemies == 0:
		print("enemies not found")
		return
	for i in enemy_array:
		i.died.connect(enemy_died)
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	levelup.connect(player.calculate_stats)
	player.game_over.connect(display_end_game_screen)
	if buttons_packed:
		active_buttons_ui = buttons_packed.instantiate()
		add_child(active_buttons_ui)
		active_buttons_ui.menu.connect(_on_menu_button_pressed)
		active_buttons_ui.inventory.connect(_on_inventory_button_pressed)


# === PASTE THIS AS ITS OWN SEPARATE FUNCTION AT THE BOTTOM OF THE SCRIPT ===
func _on_menu_button_pressed(origin: String) -> void:
	if origin == "pause_menu":
		display_pause_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		toggle_inventory()


func _on_inventory_button_pressed(_origin: String) -> void:
	toggle_inventory()


func toggle_inventory() -> void:
	if active_inventory != null and is_instance_valid(active_inventory):
		active_inventory.close_panel()
		return
	if active_pause_menu != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "InventoryLayer"
	layer.layer = 10
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	active_inventory = preload("res://scripts/inventory_panel.gd").new()
	active_inventory.name = "InventoryPanel"
	active_inventory.closed.connect(_on_inventory_closed.bind(layer))
	layer.add_child(active_inventory)
	get_tree().paused = true


func _on_inventory_closed(layer: CanvasLayer) -> void:
	active_inventory = null
	layer.queue_free()
	get_tree().paused = false


func enemy_died(exp_reward: int, drop_position: Vector2) -> void:
	killed_enemies += 1
	# Loot: coins always, sometimes roast meat.
	PlayerData.add_item("coin", randi_range(5, 15))
	if randf() < 0.3:
		PlayerData.add_item("meat", 1)
	# Points drop physically like coins: glowing orbs on the ground.
	# EXP/points are only gained when the player picks them up.
	_spawn_point_orbs(exp_reward, drop_position)
	if total_enemies > 0 and killed_enemies >= total_enemies:
		# No end screen, no new monsters: the game just continues
		# peacefully so the player can roam / collect remaining orbs.
		_show_peace_text()


func _spawn_point_orbs(total_points: int, drop_position: Vector2) -> void:
	var orb_count: int = clampi(int(total_points / 100), 3, 8)
	var base_value: int = int(total_points / orb_count)
	var remainder: int = total_points - base_value * orb_count
	for i in orb_count:
		var orb = POINT_ORB_SCRIPT.new()
		var angle: float = TAU * float(i) / float(orb_count) + randf_range(-0.3, 0.3)
		var scatter: Vector2 = Vector2.from_angle(angle) * randf_range(120.0, 220.0)
		orb.setup(base_value + (1 if i < remainder else 0), scatter)
		orb.position = drop_position + Vector2(0.0, -24.0)
		orb.collected.connect(_on_point_orb_collected)
		add_child(orb)


func _on_point_orb_collected(value: int, at_position: Vector2) -> void:
	PlayerData.add_points(value)
	AudioManager.play_point_collect()
	_show_floating_points(value, at_position)
	experience_gained(value)


func _show_floating_points(value: int, at_position: Vector2) -> void:
	var label := Label.new()
	label.text = "+%d" % value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(220.0, 64.0)
	label.position = at_position - Vector2(110.0, 96.0)
	label.z_index = 30
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(HUD_FONT_PATH):
		label.add_theme_font_override("font", load(HUD_FONT_PATH))
	label.add_theme_font_size_override("font_size", 46)
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	label.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.0))
	label.add_theme_constant_override("outline_size", 10)
	add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 72.0, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(label.queue_free)


func _make_points_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PointsHUD"
	layer.layer = 5
	add_child(layer)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	panel.offset_left = -240.0
	panel.offset_right = 240.0
	panel.offset_top = 18.0
	panel.offset_bottom = 98.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.02, 0.72)
	style.border_color = Color(1.0, 0.78, 0.25, 0.95)
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(10.0)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	_points_label = Label.new()
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_points_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_points_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(HUD_FONT_PATH):
		_points_label.add_theme_font_override("font", load(HUD_FONT_PATH))
	_points_label.add_theme_font_size_override("font_size", 48)
	_points_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	panel.add_child(_points_label)
	_update_points_hud(PlayerData.points)
	if not PlayerData.points_changed.is_connected(_update_points_hud):
		PlayerData.points_changed.connect(_update_points_hud)


func _update_points_hud(total_points: int) -> void:
	if _points_label != null:
		_points_label.text = "Points: %d" % total_points


func _show_peace_text() -> void:
	if _peace_label != null and is_instance_valid(_peace_label):
		return
	var layer := CanvasLayer.new()
	layer.name = "PeaceHUD"
	layer.layer = 6
	add_child(layer)
	_peace_label = Label.new()
	_peace_label.text = "All monsters defeated\nPeace returns to Norvana"
	_peace_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_peace_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_peace_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_peace_label.offset_left = -520.0
	_peace_label.offset_right = 520.0
	_peace_label.offset_top = -110.0
	_peace_label.offset_bottom = 110.0
	_peace_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(HUD_FONT_PATH):
		_peace_label.add_theme_font_override("font", load(HUD_FONT_PATH))
	_peace_label.add_theme_font_size_override("font_size", 64)
	_peace_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80))
	_peace_label.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.0))
	_peace_label.add_theme_constant_override("outline_size", 12)
	layer.add_child(_peace_label)
	var tween := create_tween()
	tween.tween_interval(3.2)
	tween.tween_property(_peace_label, "modulate:a", 0.0, 1.2)
	tween.tween_callback(layer.queue_free)
		
	



func experience_gained(exp_gain: int) -> void:
	print("exp gained called: ", exp_gain)        # is this firing?
	print("current level: ", PlayerData.level)    # is level 0? 
	print("current exp: ", PlayerData.experience) # what's the state?

	if PlayerData.level == LevelData.MAX_LEVEL:
		PlayerData.save_progress()
		return
	var new_experience: int = PlayerData.experience + exp_gain
	if new_experience >= LevelData.LEVEL_THRESHOLDS[PlayerData.level - 1]:
		level_up(new_experience)
	else:
		PlayerData.experience = new_experience
		PlayerData.save_progress()


func level_up(new_experience: int) -> void:
	AudioManager.play_level_up()
	print("yay, I got more powerful")
	new_experience -= LevelData.LEVEL_THRESHOLDS[PlayerData.level - 1]
	PlayerData.level += 1
	PlayerData.experience = new_experience
	PlayerData.save_progress()
	levelup.emit()


func display_end_game_screen(victorious: bool) -> void:
	get_tree().get_first_node_in_group("hud").visible = false
	if active_buttons_ui:
		active_buttons_ui.visible = false
	var end_game_screen_scene: Control = end_game_screen_packed.instantiate()
	end_game_screen_scene.victorious = victorious
	
	var scene_handler: Node = get_node("/root/SceneHandler")
	end_game_screen_scene.repeat_level.connect(scene_handler.new_game)
	end_game_screen_scene.main_menu.connect(scene_handler.load_main_menu)
	$UI.add_child(end_game_screen_scene)
	
	await get_tree().create_timer(0.9).timeout
	var player: CharacterBody2D = get_tree().get_first_node_in_group("player")
	player.set_process_mode(PROCESS_MODE_DISABLED)
	var enemies: Array = get_tree().get_nodes_in_group("enemies")
	for i: CharacterBody2D in enemies:
		i.set_process_mode(PROCESS_MODE_DISABLED)
	
	
	
	
	
func display_pause_menu() -> void:
	get_tree().get_first_node_in_group("hud").visible = false
	if active_buttons_ui:
		active_buttons_ui.visible = false
	active_pause_menu = pause_menu_packed.instantiate()
	#var buttons_scene: Control = buttons_packed.instantiate()
	$UI.add_child(active_pause_menu)
	
	var scene_handler: Node = get_node("/root/SceneHandler")
	
	active_pause_menu.resume.connect(_on_resume_pressed)
	active_pause_menu.main_menu.connect(scene_handler.load_main_menu)
	active_pause_menu.settings.connect(scene_handler.setting_open)
	active_pause_menu.exit.connect(scene_handler.exit_game)
	
	get_tree().paused = true
	
	
	
func _on_resume_pressed(origin: String) -> void:
	if origin == "pause_menu" :
		get_tree().paused = false
		
		
		if active_pause_menu:
			active_pause_menu.queue_free()
			active_pause_menu = null
			
			
		
		var hud := get_tree().get_first_node_in_group("hud") as CanvasItem
		if hud:
			hud.visible = SettingsManager.touch_controls
		if active_buttons_ui:
			active_buttons_ui.visible = SettingsManager.touch_controls
