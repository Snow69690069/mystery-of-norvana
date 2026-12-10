extends Control
## Full-screen themed Settings overlay, built in code.
## Opened from main menu and pause menu; process_mode ALWAYS so it
## works while the game is paused. Textures are Tiny Swords UI.

signal closed

const FONT_PATH := "res://assets/fonts/PirataOne-Regular.ttf"
const UI := "res://assets/tiny_swords_update010/UI/"
const UI_FREE := "res://assets/tiny_swords_free/UI Elements/UI Elements/"
const PANEL_TEX := UI + "Banners/Carved_9Slides.png"
const RIBBON_TEX := UI + "Ribbons/Ribbon_Red_3Slides.png"
const RIBBON_BLUE_TEX := UI + "Ribbons/Ribbon_Blue_3Slides.png"
const BTN_TEX := UI + "Buttons/Button_Blue_9Slides.png"
const BTN_HOVER_TEX := UI + "Buttons/Button_Hover_9Slides.png"
const BTN_PRESSED_TEX := UI + "Buttons/Button_Blue_9Slides_Pressed.png"
const BTN_RED_TEX := UI + "Buttons/Button_Red_9Slides.png"
const BTN_RED_PRESSED_TEX := UI + "Buttons/Button_Red_9Slides_Pressed.png"
const CHECK_ON_TEX := UI + "Buttons/Button_Blue.png"
const CHECK_OFF_TEX := UI + "Buttons/Button_Disable.png"
const GRABBER_TEX := UI_FREE + "Buttons/TinyRoundBlueButton.png"
const GRABBER_HL_TEX := UI_FREE + "Buttons/TinyRoundRedButton.png"

const INK := Color(0.29, 0.17, 0.08)        # dark brown on parchment
const INK_SOFT := Color(0.45, 0.30, 0.16)

## The panel is laid out at this design size, then scaled (only this
## overlay, never the global stretch settings) to fit the actual
## viewport, so it cannot overflow on smaller windows/screens.
const DESIGN_SIZE := Vector2(1920, 1080)

var _content_root: Control

var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider
var _master_value: Label
var _music_value: Label
var _sfx_value: Label
var _touch_check: CheckBox
var _fullscreen_check: CheckBox
var _language_option: OptionButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_build_ui()
	_refresh_from_settings()
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)


## Scale the design-size content to fit inside the viewport and centre
## it. The dim layer stays full-screen and unscaled.
func _fit_to_viewport() -> void:
	if _content_root == null:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var fit := minf(viewport_size.x / DESIGN_SIZE.x,
			viewport_size.y / DESIGN_SIZE.y)
	_content_root.scale = Vector2.ONE * fit
	_content_root.position = (viewport_size - DESIGN_SIZE * fit) * 0.5


func _font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH)
	return ThemeDB.fallback_font


func _tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


## Nine-patch StyleBoxTexture; falls back to a flat parchment style.
func _nine_patch(path: String, margin: float, content: float = -1.0) -> StyleBox:
	var texture := _tex(path)
	if texture == null:
		var flat := StyleBoxFlat.new()
		flat.bg_color = Color(0.93, 0.85, 0.68)
		flat.border_color = INK_SOFT
		flat.set_border_width_all(3)
		flat.set_corner_radius_all(14)
		if content >= 0.0:
			flat.set_content_margin_all(content)
		return flat
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = margin
	style.texture_margin_right = margin
	style.texture_margin_top = margin
	style.texture_margin_bottom = margin
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	if content >= 0.0:
		style.set_content_margin_all(content)
	return style


func _make_label(text: String, font_size: int = 38, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", _font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_title() -> Control:
	var ribbon := PanelContainer.new()
	ribbon.custom_minimum_size = Vector2(0, 124)
	ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _nine_patch(RIBBON_TEX, 64.0, 10.0)
	if style is StyleBoxTexture:
		(style as StyleBoxTexture).texture_margin_top = 18.0
		(style as StyleBoxTexture).texture_margin_bottom = 18.0
	ribbon.add_theme_stylebox_override("panel", style)
	var title := _make_label("Settings", 76, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.08, 0.08))
	title.add_theme_constant_override("outline_size", 10)
	ribbon.add_child(title)
	return ribbon


func _make_heading(text: String) -> Control:
	var ribbon := PanelContainer.new()
	ribbon.custom_minimum_size = Vector2(0, 80)
	ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _nine_patch(RIBBON_BLUE_TEX, 64.0, 6.0)
	if style is StyleBoxTexture:
		(style as StyleBoxTexture).texture_margin_top = 14.0
		(style as StyleBoxTexture).texture_margin_bottom = 14.0
	ribbon.add_theme_stylebox_override("panel", style)
	var label := _make_label(text, 50, Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.18, 0.25))
	label.add_theme_constant_override("outline_size", 8)
	ribbon.add_child(label)
	return ribbon


func _make_slider() -> HSlider:
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.custom_minimum_size = Vector2(140, 48)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Wooden track with a teal/gold filled portion, round button grabber.
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.42, 0.27, 0.15)
	track.border_color = Color(0.25, 0.15, 0.08)
	track.set_border_width_all(3)
	track.set_corner_radius_all(12)
	track.content_margin_top = 10
	track.content_margin_bottom = 10
	slider.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.16, 0.62, 0.66)
	fill.border_color = Color(0.08, 0.35, 0.40)
	fill.set_border_width_all(3)
	fill.set_corner_radius_all(12)
	fill.content_margin_top = 10
	fill.content_margin_bottom = 10
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var grabber := _tex(GRABBER_TEX)
	if grabber:
		slider.add_theme_icon_override("grabber", grabber)
	var grabber_hl := _tex(GRABBER_HL_TEX)
	if grabber_hl:
		slider.add_theme_icon_override("grabber_highlight", grabber_hl)
	return slider


func _make_check(text: String) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.custom_minimum_size = Vector2(0, 54)
	check.add_theme_font_override("font", _font())
	check.add_theme_font_size_override("font_size", 42)
	check.add_theme_color_override("font_color", INK)
	check.add_theme_color_override("font_hover_color", INK_SOFT)
	check.add_theme_color_override("font_pressed_color", INK)
	check.add_theme_color_override("font_focus_color", INK)
	check.add_theme_constant_override("h_separation", 18)
	var on_tex := _tex(CHECK_ON_TEX)
	if on_tex:
		check.add_theme_icon_override("checked", on_tex)
	var off_tex := _tex(CHECK_OFF_TEX)
	if off_tex:
		check.add_theme_icon_override("unchecked", off_tex)
	return check


func _style_button(button: Button, red: bool = false) -> void:
	button.add_theme_stylebox_override("normal",
		_nine_patch(BTN_RED_TEX if red else BTN_TEX, 32.0, 12.0))
	button.add_theme_stylebox_override("hover",
		_nine_patch(BTN_RED_TEX if red else BTN_HOVER_TEX, 32.0, 12.0))
	button.add_theme_stylebox_override("pressed",
		_nine_patch(BTN_RED_PRESSED_TEX if red else BTN_PRESSED_TEX, 32.0, 12.0))
	button.add_theme_stylebox_override("focus",
		_nine_patch(BTN_HOVER_TEX, 32.0, 12.0))
	button.add_theme_font_override("font", _font())
	button.add_theme_font_size_override("font_size", 46)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.85))
	button.add_theme_color_override("font_outline_color", Color(0.1, 0.12, 0.16))
	button.add_theme_constant_override("outline_size", 8)


func _make_button(text: String, red: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(230, 72)
	_style_button(button, red)
	return button


func _add_slider_row(parent: VBoxContainer, label_text: String,
		slider: HSlider) -> Label:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var label := _make_label(label_text, 42)
	label.custom_minimum_size = Vector2(260, 0)
	label.clip_text = true
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	row.add_child(slider)
	var value := _make_label("100%", 40, INK_SOFT)
	value.custom_minimum_size = Vector2(78, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value)
	parent.add_child(row)
	return value


func _build_ui() -> void:
	# Dim the game/menu behind, like the pause overlay.
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.07, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	# Everything except the dim lives under a fixed design-size root
	# that _fit_to_viewport() scales/centres to the real viewport.
	_content_root = Control.new()
	_content_root.size = DESIGN_SIZE
	add_child(_content_root)

	# Full-screen parchment panel with a small margin on every side.
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	_content_root.add_child(margin)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := _nine_patch(PANEL_TEX, 64.0)
	panel_style.content_margin_left = 52
	panel_style.content_margin_right = 52
	panel_style.content_margin_top = 40
	panel_style.content_margin_bottom = 36
	panel.add_theme_stylebox_override("panel", panel_style)
	margin.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	vbox.add_child(_make_title())

	# Two columns on landscape: Audio | Game.
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 40)
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(columns)

	var audio_col := VBoxContainer.new()
	audio_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audio_col.add_theme_constant_override("separation", 18)
	audio_col.size_flags_stretch_ratio = 1.15
	columns.add_child(audio_col)
	audio_col.add_child(_make_heading("Audio"))

	_master_slider = _make_slider()
	_master_slider.value_changed.connect(func(v: float) -> void:
		SettingsManager.set_master_volume(v / 100.0)
		_master_value.text = "%d%%" % int(v))
	_master_value = _add_slider_row(audio_col, "Master Volume", _master_slider)

	_music_slider = _make_slider()
	_music_slider.value_changed.connect(func(v: float) -> void:
		SettingsManager.set_music_volume(v / 100.0)
		_music_value.text = "%d%%" % int(v))
	_music_value = _add_slider_row(audio_col, "Music Volume", _music_slider)

	_sfx_slider = _make_slider()
	_sfx_slider.value_changed.connect(func(v: float) -> void:
		SettingsManager.set_sfx_volume(v / 100.0)
		_sfx_value.text = "%d%%" % int(v))
	_sfx_value = _add_slider_row(audio_col, "SFX Volume", _sfx_slider)

	var game_col := VBoxContainer.new()
	game_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_col.add_theme_constant_override("separation", 18)
	game_col.size_flags_stretch_ratio = 0.85
	columns.add_child(game_col)
	game_col.add_child(_make_heading("Game"))

	_touch_check = _make_check("Touch Controls")
	_touch_check.toggled.connect(func(on: bool) -> void: SettingsManager.set_touch_controls(on))
	game_col.add_child(_touch_check)

	_fullscreen_check = _make_check("Fullscreen")
	_fullscreen_check.toggled.connect(func(on: bool) -> void: SettingsManager.set_fullscreen(on))
	game_col.add_child(_fullscreen_check)

	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 18)
	var lang_label := _make_label("Language", 42)
	lang_label.custom_minimum_size = Vector2(170, 0)
	lang_label.clip_text = true
	lang_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lang_row.add_child(lang_label)
	_language_option = OptionButton.new()
	_language_option.add_item("English", 0)
	_language_option.add_item("Hindi", 1)
	_language_option.custom_minimum_size = Vector2(190, 68)
	_language_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_language_option)
	_language_option.item_selected.connect(_on_language_selected)
	lang_row.add_child(_language_option)
	game_col.add_child(lang_row)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 28)
	var reset_button := _make_button("Reset", true)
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
	_master_value.text = "%d%%" % int(SettingsManager.master_volume * 100.0)
	_music_value.text = "%d%%" % int(SettingsManager.music_volume * 100.0)
	_sfx_value.text = "%d%%" % int(SettingsManager.sfx_volume * 100.0)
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
