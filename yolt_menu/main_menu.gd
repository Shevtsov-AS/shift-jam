extends Control

## Slot 0 is the first level. All assigned slots appear in the level picker. 
var levels: Array[PackedScene]:
	get:
		return LevelManager.levels
## Match these names with Project Settings > Input Map.
@export var gameplay_actions: Array[StringName] = [
	&"move_left", &"move_right", &"jump", &"switch_world", &"ui_cancel"
]
@export var gameplay_labels := PackedStringArray([
	"Move Left", "Move Right", "Jump", "Shift Dimension", "Pause"
])
## Existing actions that also listen for Left, Right, and Up, in that order.
@export var arrow_actions: Array[StringName] = [&"move_left", &"move_right", &"jump"]
@export var music_bus: StringName = &"Master"



const SETTINGS_PATH := "user://yolt_settings.cfg"
const MODERN_BACKGROUND := preload("factory_window/modern.png")
const RETRO_BACKGROUND := preload("factory_window/retro.png")
const MODERN_BUTTON_FONT := preload("modern_buttons.fnt")
const MODERN_LABEL_FONT := preload("modern_labels.fnt")
const RETRO_BUTTON_FONT := preload("retro_buttons.fnt")
const RETRO_LABEL_FONT := preload("retro_labels.fnt")
const ARROW_KEYS: Array[Key] = [KEY_LEFT, KEY_RIGHT, KEY_UP]
const ARROW_LABELS := {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑"}
const MODERN_WORD := "YOLT"
const RETRO_WORD := "T⅃OY"
const LOGO_PIXEL := 10
const GLYPHS := {
	"Y": ["101", "010", "010"],
	"O": ["111", "101", "111"],
	"L": ["100", "100", "111"],
	"⅃": ["001", "001", "111"],
	"T": ["111", "010", "010"],
}

const MODERN := {
	"base": Color("#091a2b"), "panel": Color("#0c233c"),
	"button": Color("#102d4d"), "edge": Color("#4b84b6"),
	"text": Color("#bcefff"), "accent": Color("#ffaf44"),
	"logo": Color("#bcefff"), "logo_shadow": Color("#23517d"),
}
const RETRO := {
	"base": Color("#071b14"), "panel": Color("#0c251a"),
	"button": Color("#071b14"), "edge": Color("#62954f"),
	"text": Color("#cbf78d"), "accent": Color("#cbf78d"),
	"logo": Color("#cbf78d"),
}

@onready var logo: Control = %Logo
@onready var main_panel: Control = %MainPanel
@onready var levels_panel: Control = %LevelsPanel
@onready var settings_panel: Control = %SettingsPanel
@onready var new_game: Button = %NewGame
@onready var select_level: Button = %SelectLevel
@onready var open_settings: Button = %OpenSettings
@onready var exit_button: Button = %Exit
@onready var level_grid: GridContainer = %LevelGrid
@onready var no_levels: Label = %NoLevels
@onready var back_from_levels: Button = %BackFromLevels
@onready var back_from_settings: Button = %BackFromSettings
@onready var music_volume: HSlider = %MusicVolume
@onready var percent: Label = %Percent
@onready var controls_list: VBoxContainer = %ControlsList
@onready var status: Label = %Status

@onready var music_modern: AudioStreamPlayer = $ModernMusic
@onready var music_retro: AudioStreamPlayer = $RetroMusic

@export var main_menu_scene: PackedScene

var _retro := false
var _settings := ConfigFile.new()
var _save_timer: Timer
var _volume_dirty := false
var _opening_level := false
var _first_level_button: Button


func _ready() -> void:
	add_to_group(&"main_menu")
	logo.draw.connect(_draw_logo)
	new_game.pressed.connect(_launch_level.bind(0))
	select_level.pressed.connect(_show_levels)
	open_settings.pressed.connect(_show_settings)
	exit_button.pressed.connect(_quit_game)
	back_from_levels.pressed.connect(_show_main.bind(select_level))
	back_from_settings.pressed.connect(_show_main.bind(open_settings))
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = 0.25
	add_child(_save_timer)
	_save_timer.timeout.connect(_save_settings)
	_load_volume()
	music_volume.value_changed.connect(_volume_changed)
	_populate_levels()
	_add_arrow_bindings()
	_populate_controls()
	_apply_era()
	
	music_modern.play()
	music_retro.play()
	
	_show_main(open_settings if new_game.disabled else new_game)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SHIFT:
		_toggle_era()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel") and not main_panel.visible:
		_show_main(select_level if levels_panel.visible else open_settings)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_save_settings()


func _toggle_era() -> void:
	_retro = not _retro
	_apply_era()


func _draw_logo() -> void:
	var palette := RETRO if _retro else MODERN
	var word := RETRO_WORD if _retro else MODERN_WORD
	var cells: Array[Rect2] = []
	for index in range(4):
		var glyph: Array = GLYPHS[word[index]]
		for y in range(3):
			for x in range(3):
				if glyph[y][x] == "1":
					cells.append(Rect2((index * 4 + x) * LOGO_PIXEL, y * LOGO_PIXEL, LOGO_PIXEL, LOGO_PIXEL))
	if not _retro:
		for cell in cells:
			logo.draw_rect(Rect2(cell.position + Vector2(4, 4), cell.size), palette.logo_shadow)
	for cell in cells:
		logo.draw_rect(cell, palette.logo)


func _apply_era() -> void:
	var palette := RETRO if _retro else MODERN
	$Base.color = palette.base
	$Screen/Factory.texture = RETRO_BACKGROUND if _retro else MODERN_BACKGROUND
	main_panel.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	theme = _build_theme(palette)
	logo.queue_redraw()
	music_modern.volume_db = -80.0 if _retro else 0.0
	music_retro.volume_db = 0.0 if _retro else -80.0


func _box(fill: Color, border: Color, margin: float = 0.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, margin)
	return style


func _build_theme(palette: Dictionary) -> Theme:
	var result := Theme.new()
	var display_font := RETRO_BUTTON_FONT if _retro else MODERN_BUTTON_FONT
	result.default_font = RETRO_LABEL_FONT if _retro else MODERN_LABEL_FONT
	result.default_font_size = 8
	result.set_type_variation(&"MenuHeading", &"Label")
	result.set_type_variation(&"ControlLine", &"Label")
	result.set_font_size(&"font_size", &"MenuHeading", 16)
	result.set_font_size(&"font_size", &"ControlLine", 8)
	result.set_font(&"font", &"Button", display_font)
	result.set_font(&"font", &"MenuHeading", display_font)
	result.set_font_size(&"font_size", &"Button", 16)
	result.set_color(&"font_color", &"Label", palette.text)
	result.set_stylebox(&"panel", &"PanelContainer", _box(palette.panel, palette.edge, 6.0))
	for state in [&"normal", &"hover", &"pressed", &"disabled"]:
		var fill: Color = palette.button
		var border: Color = palette.edge
		if state == &"hover" or state == &"pressed":
			border = palette.accent
		if state == &"pressed":
			fill = palette.base
		elif state == &"disabled":
			fill = palette.panel
		var button_box := _box(fill, border, 4.0)
		button_box.content_margin_left = 8.0
		button_box.content_margin_right = 8.0
		result.set_stylebox(state, &"Button", button_box)
	var focus := _box(Color.TRANSPARENT, palette.accent)
	focus.draw_center = false
	result.set_stylebox(&"focus", &"Button", focus)
	result.set_stylebox(&"focus", &"HSlider", focus)
	result.set_stylebox(&"focus", &"ScrollContainer", focus)
	for state in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
		result.set_color(state, &"Button", palette.text)
	result.set_color(&"font_disabled_color", &"Button", palette.edge)
	result.set_stylebox(&"slider", &"HSlider", _box(palette.base, palette.edge, 2.0))
	result.set_stylebox(&"grabber_area", &"HSlider", _box(palette.edge, palette.edge, 2.0))
	result.set_stylebox(&"grabber_area_highlight", &"HSlider", _box(palette.edge, palette.edge, 2.0))
	var handle := Image.create(6, 10, false, Image.FORMAT_RGBA8)
	handle.fill(palette.accent)
	var knob := ImageTexture.create_from_image(handle)
	result.set_icon(&"grabber", &"HSlider", knob)
	result.set_icon(&"grabber_highlight", &"HSlider", knob)
	result.set_constant(&"separation", &"VBoxContainer", 4)
	result.set_constant(&"h_separation", &"GridContainer", 5)
	result.set_constant(&"v_separation", &"GridContainer", 5)
	return result


func _show_main(target: Control) -> void:
	main_panel.show()
	levels_panel.hide()
	settings_panel.hide()
	_set_status("")
	target.grab_focus()


func _show_levels() -> void:
	main_panel.hide()
	settings_panel.hide()
	levels_panel.show()
	_set_status("")
	if _first_level_button == null:
		back_from_levels.grab_focus()
	else:
		_first_level_button.grab_focus()


func _show_settings() -> void:
	main_panel.hide()
	levels_panel.hide()
	settings_panel.show()
	_set_status("" if AudioServer.get_bus_index(music_bus) >= 0 else "Music bus missing")
	music_volume.grab_focus()


func _set_status(message: String) -> void:
	status.text = message
	status.visible = not message.is_empty()


func _populate_levels() -> void:
	new_game.disabled = levels.is_empty() or levels[0] == null
	for index in range(levels.size()):
		if levels[index] == null:
			continue
		var button := Button.new()
		button.custom_minimum_size = Vector2(42, 23)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text = "%02d" % (index + 1)
		button.pressed.connect(_launch_level.bind(index))
		level_grid.add_child(button)
		if _first_level_button == null:
			_first_level_button = button
	no_levels.visible = _first_level_button == null
	level_grid.get_parent().visible = _first_level_button != null


func _launch_level(index: int) -> void:
	if _opening_level or index < 0 or index >= levels.size() or levels[index] == null:
		return
	_save_settings()
	_opening_level = true
	var error := get_tree().change_scene_to_packed(levels[index])
	if error != OK:
		_opening_level = false
		_set_status("Could not open level")
		push_error("Could not open level: " + error_string(error))


func _quit_game() -> void:
	_save_settings()
	get_tree().quit()


func _add_arrow_bindings() -> void:
	for index in range(mini(arrow_actions.size(), ARROW_KEYS.size())):
		var action := arrow_actions[index]
		if not InputMap.has_action(action):
			continue
		var key := InputEventKey.new()
		key.keycode = ARROW_KEYS[index]
		key.physical_keycode = ARROW_KEYS[index]
		if InputMap.event_is_action(key, action, true):
			continue
		key.physical_keycode = KEY_NONE
		InputMap.action_add_event(action, key)


func _populate_controls() -> void:
	for index in range(gameplay_actions.size()):
		var action := gameplay_actions[index]
		var caption := String(action)
		if index < gameplay_labels.size() and not gameplay_labels[index].is_empty():
			caption = gameplay_labels[index]
		var keys := _binding_text(action)
		if action == &"switch_world" or caption == "Shift Dimension":
			keys = OS.get_keycode_string(KEY_SHIFT)
		_add_control_row(caption, keys)


func _binding_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "Unassigned"
	var bindings := PackedStringArray()
	for event in InputMap.action_get_events(action):
		var label := event.as_text()
		if event is InputEventKey:
			var key_event := event as InputEventKey
			var code: Key = key_event.get_physical_keycode_with_modifiers() if key_event.physical_keycode != 0 else key_event.get_keycode_with_modifiers()
			label = ARROW_LABELS.get(code, OS.get_keycode_string(code))
		if not bindings.has(label):
			bindings.append(label)
	return "Unassigned" if bindings.is_empty() else " / ".join(bindings)


func _add_control_row(caption: String, keys: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 13
	var action_label := Label.new()
	action_label.text = caption
	action_label.theme_type_variation = &"ControlLine"
	action_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var binding_label := Label.new()
	binding_label.custom_minimum_size.x = 50
	binding_label.theme_type_variation = &"ControlLine"
	binding_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	binding_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	binding_label.text = keys
	binding_label.tooltip_text = keys
	binding_label.mouse_filter = Control.MOUSE_FILTER_PASS
	binding_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(action_label)
	row.add_child(binding_label)
	controls_list.add_child(row)


func _load_volume() -> void:
	var error := _settings.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not read audio settings: " + error_string(error))
	var value: Variant = _settings.get_value("audio", "music_volume", 80.0)
	var volume := 80.0
	if value is float or value is int:
		volume = clampf(float(value), 0.0, 100.0)
	music_volume.set_value_no_signal(volume)
	_apply_volume(volume)


func _volume_changed(value: float) -> void:
	_apply_volume(value)
	_volume_dirty = true
	_save_timer.start()


func _apply_volume(value: float) -> void:
	percent.text = "%d%%" % roundi(value)
	var index := AudioServer.get_bus_index(music_bus)
	if index < 0:
		return
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value/100.0, 0.0001)))
	AudioServer.set_bus_mute(index, value <= 0.0)


func _save_settings() -> void:
	if not _volume_dirty:
		return
	_settings.set_value("audio", "music_volume", music_volume.value)
	var error := _settings.save(SETTINGS_PATH)
	if error == OK:
		_volume_dirty = false
	else:
		push_warning("Could not save audio settings: " + error_string(error))
