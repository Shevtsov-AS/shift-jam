
extends Node2D

@export var is_modern: bool = true

@onready var platform: AnimatableBody2D = $AnimatableBody2D
@onready var animation_player: AnimationPlayer = $AnimatableBody2D/AnimationPlayer
@onready var collision: CollisionShape2D = $AnimatableBody2D/CollisionShape2D
@onready var tilemap: TileMapLayer = $AnimatableBody2D/TileMapLayer

var original_collision_layer: int
var original_collision_mask: int


func _ready() -> void:
	add_to_group(&"era_visuals")

	original_collision_layer = platform.collision_layer
	original_collision_mask = platform.collision_mask

	var world_manager = get_tree().get_first_node_in_group("world_manager")

	if world_manager:
		set_world_state(world_manager.in_modern)


func set_world_visuals(in_modern: bool) -> void:
	set_world_state(in_modern)


func set_world_state(in_modern: bool) -> void:
	var active := is_modern == in_modern

	# Visibility
	visible = active

	# AnimatableBody2D collision
	if active:
		platform.collision_layer = original_collision_layer
		platform.collision_mask = original_collision_mask
	else:
		platform.collision_layer = 0
		platform.collision_mask = 0

	# CollisionShape2D
	collision.set_deferred("disabled", not active)

	# TileMapLayer collision
	tilemap.set_deferred("collision_enabled", active)

	# Animation
	if active:
		animation_player.play()
	else:
		animation_player.pause()
