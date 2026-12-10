extends Control
## Shared full-screen themed overlay base (About / Inventory).
## Same look as Settings: parchment panel, ribbon title, centred
## large text. Scales only itself to the viewport — never touches
## global stretch settings. Process ALWAYS so it works paused.

signal closed

const FONT_PATH := "res://assets/fonts/PirataOne-Regular.ttf"
const UI := "res://assets/tiny_swords_update010/UI/"
const PANEL_TEX := UI + "Banners/Carved_9Slides.png"
const RIBBON_TEX := UI + "Ribbons/Ribbon_Red_3Slides.png"
const RIBBON_BLUE_TEX := UI + "Ribbons/Ribbon_Blue_3Slides.png"
const BTN_TEX := UI + "Buttons/Button_Blue_9Slides.png"
const BTN_HOVER_TEX := UI + "Buttons/Button_Hover_9Slides.png"
const BTN_PRESSED_TEX := UI + "Buttons/Button_Blue_9Slides_Pressed.png"
const BTN_RED_TEX := UI + "Buttons/Button_Red_9Slides.png"
const BTN_RED_PRESSED_TEX := UI + "Buttons/Button_Red_9Slides_Pressed.png"
# Downloaded Kenney UI Pack RPG Expansion textures (CC0), copied to
# assets/ui/kenney/ — pack UI, not generated textures.
const KENNEY := "res://assets/ui/kenney/"
const KENNEY_BTN_TEX := KENNEY + "buttonLong_brown.png"
const KENNEY_BTN_HOVER_TEX := KENNEY + "buttonLong_beige.png"
const KENNEY_BTN_PRESSED_TEX := KENNEY + "buttonLong_brown_pressed.png"

const INK := Color(0.29, 0.17, 0.08)
const INK_SOFT := Color(0.45, 0.30, 0.16)
const DESIGN_SIZE := Vector2(1920, 1080)

var panel_title: String = "Panel"
var _content_root: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_build_shell()
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)


func _build_content(_vbox: VBoxContainer) -> void:
	pass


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


func font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH)
	return ThemeDB.fallback_font


func tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func nine_patch(path: String, margin: float, content: float = -1.0) -> StyleBox:
	var texture := tex(path)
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


func make_label(text: String, font_size: int = 42,
		color: Color = INK, centre: bool = true) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if centre:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func make_title(text: String) -> Control:
	var ribbon := PanelContainer.new()
	ribbon.custom_minimum_size = Vector2(0, 124)
	ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := nine_patch(RIBBON_TEX, 64.0, 10.0)
	if style is StyleBoxTexture:
		(style as StyleBoxTexture).texture_margin_top = 18.0
		(style as StyleBoxTexture).texture_margin_bottom = 18.0
	ribbon.add_theme_stylebox_override("panel", style)
	var title := make_label(text, 76, Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.08, 0.08))
	title.add_theme_constant_override("outline_size", 10)
	ribbon.add_child(title)
	return ribbon


func make_heading(text: String) -> Control:
	var ribbon := PanelContainer.new()
	ribbon.custom_minimum_size = Vector2(0, 80)
	ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := nine_patch(RIBBON_BLUE_TEX, 64.0, 6.0)
	if style is StyleBoxTexture:
		(style as StyleBoxTexture).texture_margin_top = 14.0
		(style as StyleBoxTexture).texture_margin_bottom = 14.0
	ribbon.add_theme_stylebox_override("panel", style)
	var label := make_label(text, 50, Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.18, 0.25))
	label.add_theme_constant_override("outline_size", 8)
	ribbon.add_child(label)
	return ribbon


func make_button(text: String, red: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260, 84)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_stylebox_override("normal",
		nine_patch(BTN_RED_TEX if red else KENNEY_BTN_TEX, 24.0, 12.0))
	button.add_theme_stylebox_override("hover",
		nine_patch(BTN_RED_TEX if red else KENNEY_BTN_HOVER_TEX, 24.0, 12.0))
	button.add_theme_stylebox_override("pressed",
		nine_patch(BTN_RED_PRESSED_TEX if red else KENNEY_BTN_PRESSED_TEX, 24.0, 12.0))
	button.add_theme_stylebox_override("focus",
		nine_patch(KENNEY_BTN_HOVER_TEX, 24.0, 12.0))
	button.add_theme_font_override("font", font())
	button.add_theme_font_size_override("font_size", 46)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.85))
	button.add_theme_color_override("font_outline_color", Color(0.1, 0.12, 0.16))
	button.add_theme_constant_override("outline_size", 8)
	return button


func close_panel() -> void:
	AudioManager.play_click()
	closed.emit()
	queue_free()


func _build_shell() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.07, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_content_root = Control.new()
	_content_root.size = DESIGN_SIZE
	add_child(_content_root)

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
	var panel_style := nine_patch(PANEL_TEX, 64.0)
	panel_style.content_margin_left = 72
	panel_style.content_margin_right = 72
	panel_style.content_margin_top = 40
	panel_style.content_margin_bottom = 36
	panel.add_theme_stylebox_override("panel", panel_style)
	margin.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)
	vbox.add_child(make_title(panel_title))
	_build_content(vbox)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	var back := make_button("Back")
	back.pressed.connect(close_panel)
	buttons.add_child(back)
	vbox.add_child(buttons)
