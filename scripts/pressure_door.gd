
class_name PressureDoor
extends Node2D


@export_group("Door Visuals")
@export var modern_frames: SpriteFrames = preload(
	"res://assets/sprites/door/modern_sprite_frames.tres"
)

@export var retro_frames: SpriteFrames = preload(
	"res://assets/sprites/door/retro_sprite_frames.tres"
)

@export var modern_open_state: int = 3
@export var retro_open_state: int = 1

@export var transition_speed: float = 0.1


@export_group("Buttons")
@export var button: PressureButton
@export var buttonPermanent: PressureButtonPermanent


@onready var top_left: AnimatedSprite2D = $TopLeft
@onready var top_right: AnimatedSprite2D = $TopRight
@onready var bottom_right: AnimatedSprite2D = $BottomRight
@onready var bottom_left: AnimatedSprite2D = $BottomLeft

@onready var exit_area: Area2D = $ExitArea
@onready var exit_collision: CollisionShape2D = $ExitArea/CollisionShape2D


var is_modern := true
var is_open := false

var current_state := 0
var target_state := 0
var transition_timer := 0.0

var is_exiting := false


func _ready() -> void:
	add_to_group(&"era_visuals")

	# Exit is disabled until the door is fully open.
	exit_area.monitoring = false
	exit_collision.disabled = true

	exit_area.body_entered.connect(_on_exit_area_body_entered)

	# Connect pressure buttons.
	if button:
		button.button_pressed.connect(open_door)
		button.button_unpressed.connect(close_door)

		is_open = button.is_pressed

	if buttonPermanent:
		buttonPermanent.button_pressed.connect(open_door)
		is_open = buttonPermanent.is_pressed or is_open

	# Get current world visuals.
	var world_manager = get_tree().get_first_node_in_group(
		"world_manager"
	)

	if world_manager:
		set_world_visuals(world_manager.in_modern)
	else:
		set_world_visuals(true)


func _process(delta: float) -> void:
	if current_state == target_state:
		return

	if transition_speed <= 0.0:
		current_state = target_state
		update_door()
		update_exit_area()
		return

	transition_timer += delta

	if transition_timer >= transition_speed:
		transition_timer -= transition_speed

		if current_state < target_state:
			current_state += 1
		else:
			current_state -= 1

		update_door()
		update_exit_area()


func open_door() -> void:
	is_open = true

	target_state = (
		modern_open_state if is_modern
		else retro_open_state
	)

	print("Door opening to state: ", target_state)

	update_exit_area()


func close_door() -> void:
	# A permanent button keeps the door open.
	if buttonPermanent and buttonPermanent.is_pressed:
		return

	is_open = false
	target_state = 0

	print("Door closing")

	update_exit_area()


func set_world_visuals(in_modern: bool) -> void:
	is_modern = in_modern

	var frames := modern_frames if is_modern else retro_frames

	top_left.sprite_frames = frames
	top_right.sprite_frames = frames
	bottom_right.sprite_frames = frames
	bottom_left.sprite_frames = frames

	# Preserve the open/closed state when switching eras.
	target_state = (
		modern_open_state if is_open and is_modern
		else retro_open_state if is_open
		else 0
	)

	current_state = target_state
	transition_timer = 0.0

	update_door()
	update_exit_area()


func update_door() -> void:
	var base_frame := current_state * 4

	top_left.frame = base_frame
	top_right.frame = base_frame + 1
	bottom_right.frame = base_frame + 2
	bottom_left.frame = base_frame + 3


func update_exit_area() -> void:
	var open_state := (
		modern_open_state if is_modern
		else retro_open_state
	)

	var should_enable := (
		is_open and current_state == open_state
	)

	if exit_area.monitoring != should_enable:
		exit_area.set_deferred("monitoring", should_enable)

	if exit_collision.disabled == should_enable:
		exit_collision.set_deferred(
			"disabled",
			not should_enable
		)


func _on_exit_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group(&"player"):
		return

	if not is_open:
		return

	if is_exiting:
		return

	is_exiting = true

	LevelManager.load_next_level()
