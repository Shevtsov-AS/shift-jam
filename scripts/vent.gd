class_name Vent
extends Node2D

@export var modern_frames: SpriteFrames = preload(
	"res://assets/sprites/vent/modern_sprite_frames.tres"
)

@export var retro_frames: SpriteFrames = preload(
	"res://assets/sprites/vent/retro_sprite_frames.tres"
)

@export var transition_speed: float = 0.1

@onready var top_left: AnimatedSprite2D = $TopLeft
@onready var top_right: AnimatedSprite2D = $TopRight
@onready var bottom_right: AnimatedSprite2D = $BottomRight
@onready var bottom_left: AnimatedSprite2D = $BottomLeft

var is_modern := true
var current_state := 0
var transition_timer := 0.0


func _ready() -> void:
	add_to_group(&"era_visuals")

	var world_manager = get_tree().get_first_node_in_group(
		"world_manager"
	)

	if world_manager:
		set_world_visuals(world_manager.in_modern)
	else:
		set_world_visuals(true)


func _process(delta: float) -> void:
	transition_timer += delta

	if transition_timer >= transition_speed:
		transition_timer = 0.0

		var max_state := 3 if is_modern else 1

		current_state += 1

		if current_state > max_state:
			current_state = 0

		update_vent()


func set_world_visuals(in_modern: bool) -> void:
	is_modern = in_modern

	var frames := modern_frames if is_modern else retro_frames

	top_left.sprite_frames = frames
	top_right.sprite_frames = frames
	bottom_right.sprite_frames = frames
	bottom_left.sprite_frames = frames

	current_state = 0
	transition_timer = 0.0

	update_vent()


func update_vent() -> void:
	var base_frame := current_state * 4

	top_left.frame = base_frame
	top_right.frame = base_frame + 1
	bottom_right.frame = base_frame + 2
	bottom_left.frame = base_frame + 3
