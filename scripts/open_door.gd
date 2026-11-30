
extends Node2D

@export var modern_frames: SpriteFrames = preload(
	"res://assets/sprites/door/modern_sprite_frames.tres"
)

@export var retro_frames: SpriteFrames = preload(
	"res://assets/sprites/door/retro_sprite_frames.tres"
)

@export var modern_open_state: int = 3
@export var retro_open_state: int = 1

@onready var top_left: AnimatedSprite2D = $TopLeft
@onready var top_right: AnimatedSprite2D = $TopRight
@onready var bottom_right: AnimatedSprite2D = $BottomRight
@onready var bottom_left: AnimatedSprite2D = $BottomLeft

@onready var exit_area: Area2D = $ExitArea
@onready var exit_collision: CollisionShape2D = $ExitArea/CollisionShape2D

var is_modern := true
var is_exiting := false


func _ready() -> void:
	add_to_group(&"era_visuals")

	# This door is always open, so its exit is always active.
	exit_area.body_entered.connect(_on_exit_area_body_entered)

	var world_manager = get_tree().get_first_node_in_group(
		"world_manager"
	)

	if world_manager:
		set_world_visuals(world_manager.in_modern)
	else:
		set_world_visuals(true)


func set_world_visuals(in_modern: bool) -> void:
	is_modern = in_modern

	var frames := modern_frames if is_modern else retro_frames

	top_left.sprite_frames = frames
	top_right.sprite_frames = frames
	bottom_right.sprite_frames = frames
	bottom_left.sprite_frames = frames

	update_door()


func update_door() -> void:
	var open_state := (
		modern_open_state if is_modern else retro_open_state
	)

	var base_frame := open_state * 4

	top_left.frame = base_frame
	top_right.frame = base_frame + 1
	bottom_right.frame = base_frame + 2
	bottom_left.frame = base_frame + 3


func _on_exit_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return

	if is_exiting:
		return

	is_exiting = true
	LevelManager.load_next_level()
