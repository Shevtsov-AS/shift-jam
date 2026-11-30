extends Control

const MODERN_ART := preload("res://ending/ending_modern.png")
const RETRO_ART := preload("res://ending/ending_retro.png")
const MENU_SCENE := "res://yolt_menu/main_menu.tscn"

@onready var artwork: TextureRect = $Artwork

var retro := false


func _ready() -> void:
	artwork.texture = MODERN_ART


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return

	get_viewport().set_input_as_handled()

	if key.keycode == KEY_SHIFT or key.physical_keycode == KEY_SHIFT:
		retro = not retro
		artwork.texture = RETRO_ART if retro else MODERN_ART
		return

	get_tree().change_scene_to_file(MENU_SCENE)
