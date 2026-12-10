extends Control


signal new_game_pressed(origin: String)
signal settings_pressed(origin: String)
signal about_pressed(origin: String)
signal exit_pressed(origin: String)


func _on_new_game_pressed() -> void:
	AudioManager.play_click()
	new_game_pressed.emit("main_menu")


func _on_settings_pressed() -> void:
	AudioManager.play_click()
	settings_pressed.emit("main_menu")


func _on_about_pressed() -> void:
	AudioManager.play_click()
	about_pressed.emit("main_menu")


func _on_exit_pressed() -> void:
	AudioManager.play_click()
	exit_pressed.emit("main_menu")
