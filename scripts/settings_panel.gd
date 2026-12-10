extends Control
## Settings panel, built in code. Opened from main menu and pause menu.
## process_mode is ALWAYS so it works while the game is paused.

signal closed

const FONT_PATH := "res://assets/fonts/PirataOne-Regular.ttf"

var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider
var _touch_check: CheckBox
var _fullscreen_check: CheckBox
var _language_option: OptionButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_refresh_from_settings()


func _font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH)
	return ThemeDB.fallback_font


func _make_label(text: String, size: int = 36) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", _font())
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	return label


func _make_slider() -> HSlider:
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.custom_minimum_size = Vector2(420, 40)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return slider


func _make_check(text: String) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.add_theme_font_override("font", _font())
	check.add_theme_font_size_override("font_size", 34)
	check.add_theme_color_override("font_color", Color.WHITE)
	return check


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260, 64)
	button.add_theme_font_override("font", _font())
	button.add_theme_font_size_override("font_size", 36)
	return button


func _add_row(parent: VBoxContainer, label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	var label := _make_label(label_text)
	label.custom_minimum_size = Vector2(280, 0)
	row.add_child(label)
	row.add_child(control)
	parent.add_child(row)


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.16, 0.95)
	style.border_color = Color(0.85, 0.7, 0.35)
	style.set_border_width_all(3)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(36)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var title := _make_label("Settings", 56)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_master_slider = _make_slider()
	_master_slider.value_changed.connect(func(v: float) -> void: SettingsManager.set_master_volume(v / 100.0))
	_add_row(vbox, "Master Volume", _master_slider)

	_music_slider = _make_slider()
	_music_slider.value_changed.connect(func(v: float) -> void: SettingsManager.set_music_volume(v / 100.0))
	_add_row(vbox, "Music Volume", _music_slider)

	_sfx_slider = _make_slider()
	_sfx_slider.value_changed.connect(func(v: float) -> void: SettingsManager.set_sfx_volume(v / 100.0))
	_add_row(vbox, "SFX Volume", _sfx_slider)

	_touch_check = _make_check("Touch Controls")
	_touch_check.toggled.connect(func(on: bool) -> void: SettingsManager.set_touch_controls(on))
	vbox.add_child(_touch_check)

	_fullscreen_check = _make_check("Fullscreen")
	_fullscreen_check.toggled.connect(func(on: bool) -> void: SettingsManager.set_fullscreen(on))
	vbox.add_child(_fullscreen_check)

	_language_option = OptionButton.new()
	_language_option.add_item("English", 0)
	_language_option.add_item("Hindi", 1)
	_language_option.custom_minimum_size = Vector2(300, 52)
	_language_option.add_theme_font_override("font", _font())
	_language_option.add_theme_font_size_override("font_size", 32)
	_language_option.item_selected.connect(_on_language_selected)
	_add_row(vbox, "Language", _language_option)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	var reset_button := _make_button("Reset")
	reset_button.pressed.connect(_on_reset_pressed)
	buttons.add_child(reset_button)
	var back_button := _make_button("Back")
	back_button.pressed.connect(_on_back_pressed)
	buttons.add_child(back_button)
	vbox.add_child(buttons)


func _refresh_from_settings() -> void:
	_master_slider.set_value_no_signal(SettingsManager.master_volume * 100.0)
	_music_slider.set_value_no_signal(SettingsManager.music_volume * 100.0)
	_sfx_slider.set_value_no_signal(SettingsManager.sfx_volume * 100.0)
	_touch_check.set_pressed_no_signal(SettingsManager.touch_controls)
	_fullscreen_check.set_pressed_no_signal(SettingsManager.fullscreen)
	_language_option.select(1 if SettingsManager.language == "hi" else 0)


func _on_language_selected(index: int) -> void:
	# Stored only for now; translations are not wired up yet.
	SettingsManager.set_language("hi" if index == 1 else "en")


func _on_reset_pressed() -> void:
	AudioManager.play_click()
	SettingsManager.reset_settings()
	_refresh_from_settings()


func _on_back_pressed() -> void:
	AudioManager.play_click()
	closed.emit()
	queue_free()
