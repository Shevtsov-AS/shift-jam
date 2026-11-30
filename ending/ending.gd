extends Control

const DESIGN_SIZE := Vector2(384, 216)
const MODERN_ART := preload("res://ending/ending_modern.png")
const RETRO_ART := preload("res://ending/ending_retro.png")
const MODERN_FONT := preload("res://ending/fonts/modern_buttons.fnt")
const RETRO_FONT := preload("res://ending/fonts/retro_buttons.fnt")

@export_file("*.tscn") var main_menu_path := "res://yolt_menu/main_menu.tscn"

@onready var screen: Control = $Screen
@onready var artwork: TextureRect = $Screen/Artwork
@onready var message: Label = $Screen/Message

var _retro := false


func _ready() -> void:
	screen.size = DESIGN_SIZE
	resized.connect(_fit)
	_fit()
	_apply_style()


func _fit() -> void:
	var factor := minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	if factor <= 0.0:
		return
	screen.scale = Vector2(factor, factor)
	screen.position = ((size - DESIGN_SIZE * factor) * 0.5).round()


func _apply_style() -> void:
	artwork.texture = RETRO_ART if _retro else MODERN_ART
	message.add_theme_font_override(&"font", RETRO_FONT if _retro else MODERN_FONT)
	message.add_theme_color_override(&"font_color", Color("#c5dc84") if _retro else Color("#abd2cc"))


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return

	get_viewport().set_input_as_handled()
	if key.keycode == KEY_SHIFT or key.physical_keycode == KEY_SHIFT:
		_retro = not _retro
		_apply_style()
		return

	var error := get_tree().change_scene_to_file(main_menu_path)
	if error != OK:
		push_error("Could not open the main menu: " + error_string(error))
