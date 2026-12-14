class_name BenchmarkHUD
extends CanvasLayer
## Minimal premium HUD for the G-BAS-001 benchmark.
## Contains: BAS branding, two fighter name plates + discreet health bars,
## a round timer (display-only), a transparent directional pad and
## attack/defence buttons that are clearly marked INACTIVE (no combat yet),
## plus working Pause and Restart.
##
## Health bars and timer are presentation placeholders only — they are not
## driven by any gameplay system in this build.

signal restart_requested

@export var fighter_a_name: String = "FIGHTER A"
@export var fighter_b_name: String = "FIGHTER B"

const ACCENT := Color(0.84, 0.67, 0.35)
const INK := Color(0.93, 0.95, 0.97)
const MUTED := Color(0.62, 0.66, 0.72)
const PANEL := Color(0.08, 0.09, 0.11, 0.55)

var _timer_label: Label
var _time_left: float = 99.0
var _pause_overlay: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build_root()
	_build_top_bar()
	_build_controls()
	_build_pause_button()
	_build_pause_overlay()


func _build_root() -> void:
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)


func _root() -> Control:
	return get_node("Root")


func _build_top_bar() -> void:
	# BAS branding, centred top.
	var brand := Label.new()
	brand.text = "BLOOD AND SAND"
	brand.add_theme_font_size_override("font_size", 20)
	brand.add_theme_color_override("font_color", ACCENT)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.set_anchors_preset(Control.PRESET_CENTER_TOP)
	brand.anchor_left = 0.5
	brand.anchor_right = 0.5
	brand.offset_left = -140
	brand.offset_right = 140
	brand.offset_top = 10
	brand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root().add_child(brand)

	var tag := Label.new()
	tag.text = "G-BAS-001 · The Visual Foundation"
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", MUTED)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.anchor_left = 0.5
	tag.anchor_right = 0.5
	tag.offset_left = -160
	tag.offset_right = 160
	tag.offset_top = 36
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root().add_child(tag)

	_build_health_plate(fighter_a_name, true)
	_build_health_plate(fighter_b_name, false)
	_build_timer()


func _build_health_plate(fighter_name: String, left: bool) -> void:
	var box := VBoxContainer.new()
	box.anchor_top = 0.0
	box.offset_top = 16
	if left:
		box.anchor_left = 0.0
		box.offset_left = 20
		box.offset_right = 320
	else:
		box.anchor_left = 1.0
		box.anchor_right = 1.0
		box.offset_left = -320
		box.offset_right = -20
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var name_label := Label.new()
	name_label.text = fighter_name
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.add_theme_color_override("font_color", INK)
	name_label.horizontal_alignment = (HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_RIGHT)
	box.add_child(name_label)

	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(300, 10)
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.11, 0.13, 0.8)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = (Color(0.80, 0.30, 0.28) if left else Color(0.82, 0.62, 0.28))
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)

	_root().add_child(box)


func _build_timer() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.offset_left = -34
	panel.offset_right = 34
	panel.offset_top = 58
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", sb)

	_timer_label = Label.new()
	_timer_label.text = "99"
	_timer_label.add_theme_font_size_override("font_size", 26)
	_timer_label.add_theme_color_override("font_color", INK)
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(_timer_label)
	_root().add_child(panel)


func _build_controls() -> void:
	# Transparent directional pad (bottom-left) — INACTIVE.
	var dpad := _inactive_round("", Vector2(120, 120))
	dpad.anchor_top = 1.0
	dpad.anchor_bottom = 1.0
	dpad.offset_left = 28
	dpad.offset_top = -148
	dpad.offset_bottom = -28
	var dlabel := Label.new()
	dlabel.text = "MOVE\n(inactive)"
	dlabel.add_theme_font_size_override("font_size", 11)
	dlabel.add_theme_color_override("font_color", MUTED)
	dlabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlabel.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dpad.add_child(dlabel)

	# Attack / defence buttons (bottom-right) — INACTIVE.
	var attack := _inactive_round("ATK", Vector2(84, 84))
	attack.anchor_left = 1.0
	attack.anchor_right = 1.0
	attack.anchor_top = 1.0
	attack.anchor_bottom = 1.0
	attack.offset_left = -118
	attack.offset_right = -34
	attack.offset_top = -108
	attack.offset_bottom = -24

	var block := _inactive_round("DEF", Vector2(72, 72))
	block.anchor_left = 1.0
	block.anchor_right = 1.0
	block.anchor_top = 1.0
	block.anchor_bottom = 1.0
	block.offset_left = -210
	block.offset_right = -138
	block.offset_top = -92
	block.offset_bottom = -20


func _inactive_round(text: String, size: Vector2) -> Control:
	var btn := Button.new()
	btn.text = text
	btn.disabled = true
	btn.custom_minimum_size = size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.9, 0.9, 0.95, 0.10)
	sb.border_color = Color(0.9, 0.9, 0.95, 0.22)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(int(size.x * 0.5))
	btn.add_theme_stylebox_override("disabled", sb)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_color_override("font_disabled_color", Color(0.85, 0.87, 0.9, 0.55))
	_root().add_child(btn)
	return btn


func _build_pause_button() -> void:
	var btn := Button.new()
	btn.text = "❚❚"
	btn.custom_minimum_size = Vector2(44, 44)
	btn.anchor_left = 1.0
	btn.anchor_right = 1.0
	btn.offset_left = -60
	btn.offset_right = -16
	btn.offset_top = 14
	btn.offset_bottom = 58
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_toggle_pause)
	_root().add_child(btn)


func _build_pause_overlay() -> void:
	_pause_overlay = Control.new()
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.visible = false
	_pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(dim)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.set_anchors_preset(Control.PRESET_CENTER)
	col.offset_left = -110
	col.offset_right = 110
	col.offset_top = -80
	col.offset_bottom = 80
	col.add_theme_constant_override("separation", 14)

	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	var resume := Button.new()
	resume.text = "Resume"
	resume.custom_minimum_size = Vector2(220, 46)
	resume.pressed.connect(_toggle_pause)
	col.add_child(resume)

	var restart := Button.new()
	restart.text = "Restart benchmark"
	restart.custom_minimum_size = Vector2(220, 46)
	restart.pressed.connect(func(): restart_requested.emit())
	col.add_child(restart)

	_pause_overlay.add_child(col)
	_root().add_child(_pause_overlay)


func _toggle_pause() -> void:
	var p := not get_tree().paused
	get_tree().paused = p
	_pause_overlay.visible = p


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if _time_left > 0.0:
		_time_left = maxf(0.0, _time_left - delta)
		if _timer_label != null:
			_timer_label.text = str(int(ceil(_time_left)))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_P, KEY_ESCAPE:
				_toggle_pause()
			KEY_R:
				restart_requested.emit()
