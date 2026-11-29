class_name ConveyorBelt
extends StaticBody2D

enum BeltDirection {
	RIGHT,
	LEFT,
	OFF
}

@export var modern_frames: SpriteFrames = preload(
	"res://assets/sprites/conveyor/modern_sprite_frames.tres"
)
@export var retro_frames: SpriteFrames = preload(
	"res://assets/sprites/conveyor/retro_sprite_frames.tres"
)

@export var default_direction: BeltDirection = BeltDirection.RIGHT
@export var button_direction: BeltDirection = BeltDirection.LEFT

@export var push_speed: float = 100.0
@export var transition_speed: float = 0.1

@export var button: PressureButton
@export var buttonPermanent: PressureButtonPermanent

@onready var left: AnimatedSprite2D = $Left
@onready var middle: AnimatedSprite2D = $Middle
@onready var right: AnimatedSprite2D = $Right

var is_modern := true
var current_direction: BeltDirection

var current_state := 0
var transition_timer := 0.0


func _ready() -> void:
	add_to_group(&"era_visuals")

	current_direction = default_direction

	if button:
		button.button_pressed.connect(activate_button)
		button.button_unpressed.connect(reset_direction)

		if button.is_pressed:
			activate_button()

	if buttonPermanent:
		buttonPermanent.button_pressed.connect(activate_button)

	update_direction()

	var world_manager = get_tree().get_first_node_in_group(
		"world_manager"
	)

	if world_manager:
		set_world_visuals(world_manager.in_modern)
	else:
		set_world_visuals(true)


func _process(delta: float) -> void:
	if current_direction == BeltDirection.OFF:
		return

	transition_timer += delta

	if transition_timer >= transition_speed:
		transition_timer = 0.0

		var max_state := 3 if is_modern else 1

		if current_direction == BeltDirection.RIGHT:
			current_state = (current_state + 1) % (max_state + 1)
		else:
			current_state = (current_state - 1 + max_state + 1) % (max_state + 1)

		update_belt()


# Direction

func activate_button() -> void:
	set_direction(button_direction)


func reset_direction() -> void:
	set_direction(default_direction)


func set_direction(direction: BeltDirection) -> void:
	current_direction = direction
	update_direction()


func update_direction() -> void:
	match current_direction:
		BeltDirection.RIGHT:
			constant_linear_velocity = Vector2(push_speed, 0)

		BeltDirection.LEFT:
			constant_linear_velocity = Vector2(-push_speed, 0)

		BeltDirection.OFF:
			constant_linear_velocity = Vector2.ZERO


# World visuals

func set_world_visuals(in_modern: bool) -> void:
	is_modern = in_modern

	var frames := modern_frames if is_modern else retro_frames

	left.sprite_frames = frames
	middle.sprite_frames = frames
	right.sprite_frames = frames

	current_state = 0
	transition_timer = 0.0

	update_belt()


func update_belt() -> void:
	var base_frame := current_state * 3

	left.frame = base_frame
	middle.frame = base_frame + 1
	right.frame = base_frame + 2
