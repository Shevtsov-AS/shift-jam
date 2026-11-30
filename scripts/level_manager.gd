
extends Node

const ENDING_SCENE := preload("res://ending/ending.tscn")

@export_group("Level Configuration")
@export var levels: Array[PackedScene] = []

@export var main_menu_scene: PackedScene


var is_loading := false


func load_level(index: int) -> void:
	if is_loading:
		return

	if index < 0 or index >= levels.size():
		push_error("LevelManager: Invalid level index!")
		return

	if levels[index] == null:
		push_error("LevelManager: Level is empty!")
		return

	_change_scene(levels[index])


func load_next_level() -> void:
	if is_loading:
		return

	var current_scene := get_tree().current_scene

	if current_scene == null:
		push_error("LevelManager: Current scene not found!")
		return

	var current_index := -1

	for i in range(levels.size()):
		if levels[i] == null:
			continue

		if levels[i].resource_path == current_scene.scene_file_path:
			current_index = i
			break

	if current_index == -1:
		push_error("LevelManager: Current level not found in levels array!")
		return

	var next_index := current_index + 1

	if next_index >= levels.size():
		_change_scene(ENDING_SCENE)
		return

	load_level(next_index)


func return_to_main_menu() -> void:
	if main_menu_scene == null:
		push_error("LevelManager: Main Menu scene is not assigned!")
		return

	_change_scene(main_menu_scene)


func _change_scene(scene: PackedScene) -> void:
	if is_loading:
		return

	is_loading = true
	_change_scene_deferred.call_deferred(scene)


func _change_scene_deferred(scene: PackedScene) -> void:
	var error: Error = get_tree().change_scene_to_packed(scene)

	if error != OK:
		is_loading = false
		push_error(
			"LevelManager: Scene transition failed: "
			+ error_string(error)
		)

func _ready() -> void:
	get_tree().scene_changed.connect(_on_scene_changed)


func _on_scene_changed() -> void:
	is_loading = false
