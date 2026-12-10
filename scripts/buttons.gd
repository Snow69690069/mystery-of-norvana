extends CanvasLayer

signal menu(origin: String)


func _ready() -> void:
	visible = SettingsManager.touch_controls



func _on_menu_pressed() -> void:
	AudioManager.play_click()
	menu.emit("pause_menu")


func _on_inventory_pressed() -> void:
	pass # Replace with function body.
