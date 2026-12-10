extends CanvasLayer

signal menu(origin: String)
signal inventory(origin: String)

const BAG_TEXTURE_PATH := "res://assets/ui/inventory_bag.png"
const BAG_FALLBACK_PATH := "res://assets/tiny_swords_free/UI Elements/UI Elements/Icons/Icon_05.png"


func _ready() -> void:
	visible = SettingsManager.touch_controls
	# Deferred: HUD Control layout/global position is not final in
	# _ready, and the bag texture may not have imported yet on a
	# fresh pull (that left the inventory button invisible).
	call_deferred("_fix_inventory_button")


func _fix_inventory_button() -> void:
	var button := get_node_or_null("Control/Inventory") as TouchScreenButton
	if button == null:
		return
	button.visible = true
	button.modulate = Color.WHITE
	button.z_index = 50
	if button.texture_normal == null:
		var path: String = BAG_TEXTURE_PATH if ResourceLoader.exists(BAG_TEXTURE_PATH) else BAG_FALLBACK_PATH
		if ResourceLoader.exists(path):
			var texture: Texture2D = load(path)
			button.texture_normal = texture
			button.texture_pressed = texture
	if button.texture_normal != null:
		# Display ~128px wide whatever texture ended up loaded.
		var width: float = maxf(float(button.texture_normal.get_width()), 1.0)
		var display_scale: float = 128.0 / width
		button.scale = Vector2(display_scale, display_scale)
	# Big tap target: shape radius is scaled by the node scale, so
	# 120 * 0.5 = 60px effective (was 30 * 0.5 = 15px, nearly
	# untappable).
	var shape := CircleShape2D.new()
	shape.radius = 120.0
	button.shape = shape


func _on_menu_pressed() -> void:
	AudioManager.play_click()
	menu.emit("pause_menu")


func _on_inventory_pressed() -> void:
	AudioManager.play_click()
	inventory.emit("hud")
