extends CanvasLayer

@export_file("*.tscn") var main_menu_path := "res://yolt_menu/main_menu.tscn"

const RETRO_FONT := preload("retro_buttons.fnt")
const MODERN_FONT := preload("modern_buttons.fnt")

@onready var overlay: Control = %Overlay
@onready var shade: ColorRect = %Shade
@onready var resume_button: Button = %Resume
@onready var status: Label = %Status

var _owns_pause := false


func _ready() -> void:
	resume_button.pressed.connect(_resume)
	%Reload.pressed.connect(_leave_level.bind(true))
	%QuitToMenu.pressed.connect(_leave_level.bind(false))


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel"):
		return
	if not _owns_pause and get_tree().paused:
		return
	get_viewport().set_input_as_handled()
	if _owns_pause:
		_resume()
	else:
		_open()


func _exit_tree() -> void:
	if _owns_pause:
		get_tree().paused = false


func _open() -> void:
	var manager := get_tree().get_first_node_in_group(&"world_manager")
	var retro: bool = manager != null and manager.get("in_modern") == false
	overlay.theme = _make_theme(retro)
	shade.color = Color("#121b15cc") if retro else Color("#0a101abf")
	status.hide()
	_owns_pause = true
	get_tree().paused = true
	overlay.show()
	resume_button.grab_focus()


func _resume() -> void:
	_owns_pause = false
	overlay.hide()
	get_tree().paused = false


func _leave_level(reload: bool) -> void:
	if not _owns_pause:
		return
	var tree := get_tree()
	_resume()
	var error := tree.reload_current_scene() if reload else tree.change_scene_to_file(main_menu_path)
	if error != OK:
		_open()
		status.text = "Could not reload level" if reload else "Could not open main menu"
		status.show()
		push_error(status.text + ": " + error_string(error))


func _make_theme(retro: bool) -> Theme:
	var result := Theme.new()
	result.default_font = RETRO_FONT if retro else MODERN_FONT
	result.default_font_size = 16

	var panel := Color("#17251c") if retro else Color("#223644")
	var button := Color("#17251c") if retro else Color("#172635")
	var edge := Color("#4d6947") if retro else Color("#405c6b")
	var accent := Color("#c5dc84") if retro else Color("#e8ab58")
	var text := Color("#c5dc84") if retro else Color("#abd2cc")
	result.set_stylebox(&"panel", &"PanelContainer", _box(panel, edge, 10))
	result.set_stylebox(&"normal", &"Button", _box(button, edge, 4))
	result.set_stylebox(&"hover", &"Button", _box(button, accent, 4))
	result.set_stylebox(&"pressed", &"Button", _box(panel, accent, 4))
	var focus := _box(Color.TRANSPARENT, accent, 4)
	focus.draw_center = false
	result.set_stylebox(&"focus", &"Button", focus)
	result.set_color(&"font_color", &"Label", text)
	for state in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
		result.set_color(state, &"Button", text)
	return result


func _box(fill: Color, border: Color, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, margin)
	return style
