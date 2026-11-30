extends Node2D

@export_group("Platform Settings")
@export var is_modern: bool = true

@export var move_direction: Vector2 = Vector2.RIGHT
@export var move_distance: float = 100.0
@export var travel_time: float = 2.0
@export var wait_time: float = 0.0
@export var loop: bool = true

@export_group("Movement")
@export var start_at_end: bool = false

@onready var platform: AnimatableBody2D = $AnimatableBody2D
@onready var collision: CollisionShape2D = $AnimatableBody2D/CollisionShape2D
@onready var tilemap: TileMapLayer = $AnimatableBody2D/TileMapLayer

var original_collision_layer: int
var original_collision_mask: int

var start_position: Vector2
var end_position: Vector2

var progress := 0.0
var moving_forward := true
var wait_timer := 0.0


func _ready() -> void:
	add_to_group(&"era_visuals")

	platform.sync_to_physics = true

	original_collision_layer = platform.collision_layer
	original_collision_mask = platform.collision_mask

	tilemap.set_deferred("collision_enabled", false)

	start_position = platform.position

	var direction := move_direction.normalized()

	end_position = start_position + direction * move_distance

	if start_at_end:
		platform.position = end_position
		progress = 1.0
		moving_forward = false

	var world_manager = get_tree().get_first_node_in_group("world_manager")

	if world_manager:
		set_world_state(world_manager.in_modern)


func _physics_process(delta: float) -> void:
	if travel_time <= 0.0:
		return

	if wait_timer > 0.0:
		wait_timer -= delta
		return

	var direction := 1.0 if moving_forward else -1.0

	progress += direction * delta / travel_time

	if progress >= 1.0:
		progress = 1.0
		reached_endpoint()

	elif progress <= 0.0:
		progress = 0.0
		reached_endpoint()

	platform.position = start_position.lerp(end_position, progress)


func reached_endpoint() -> void:
	if not loop:
		return

	moving_forward = not moving_forward
	wait_timer = wait_time


func set_world_visuals(in_modern: bool) -> void:
	set_world_state(in_modern)


func set_world_state(in_modern: bool) -> void:
	var active := is_modern == in_modern

	visible = active

	if active:
		platform.collision_layer = original_collision_layer
		platform.collision_mask = original_collision_mask
	else:
		platform.collision_layer = 0
		platform.collision_mask = 0

	collision.set_deferred("disabled", not active)
