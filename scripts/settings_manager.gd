extends Node
## Autoload: loads, applies and persists game settings (user://settings.cfg).

signal settings_changed

const SAVE_PATH := "user://settings.cfg"

var master_volume: float = 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var touch_controls: bool = true
var fullscreen: bool = false
var language: String = "en"


func _ready() -> void:
	_ensure_audio_buses()
	load_settings()
	apply_all()


func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 1.0)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", 1.0)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 1.0)), 0.0, 1.0)
	touch_controls = bool(cfg.get_value("gameplay", "touch_controls", true))
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	language = str(cfg.get_value("gameplay", "language", "en"))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("gameplay", "touch_controls", touch_controls)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("gameplay", "language", language)
	cfg.save(SAVE_PATH)


func reset_settings() -> void:
	master_volume = 1.0
	music_volume = 1.0
	sfx_volume = 1.0
	touch_controls = true
	fullscreen = false
	language = "en"
	apply_all()
	save_settings()
	settings_changed.emit()


func apply_all() -> void:
	_apply_bus_volume("Master", master_volume)
	_apply_bus_volume("Music", music_volume)
	_apply_bus_volume("SFX", sfx_volume)
	apply_fullscreen()
	apply_touch_controls()


func _apply_bus_volume(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, value <= 0.001)
	if value > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(value))


func apply_fullscreen() -> void:
	# Harmless on mobile (already fullscreen); useful on desktop.
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func apply_touch_controls() -> void:
	# Only touch HUD visibility during gameplay; pause/end screens manage it.
	if get_tree().paused:
		return
	for node in get_tree().get_nodes_in_group("hud"):
		if node is CanvasItem:
			(node as CanvasItem).visible = touch_controls


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume("Master", master_volume)
	save_settings()
	settings_changed.emit()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume("Music", music_volume)
	save_settings()
	settings_changed.emit()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume("SFX", sfx_volume)
	save_settings()
	settings_changed.emit()


func set_touch_controls(value: bool) -> void:
	touch_controls = value
	apply_touch_controls()
	save_settings()
	settings_changed.emit()


func set_fullscreen(value: bool) -> void:
	fullscreen = value
	apply_fullscreen()
	save_settings()
	settings_changed.emit()


func set_language(value: String) -> void:
	language = value
	save_settings()
	settings_changed.emit()
