extends CharacterBody2D

@export var speed: float = 100.0
@export var jump_speed: float = 350.0
@export var gravity: float = 980.0

@export var unstuck_step: float = 4.0
@export var max_unstuck_distance: float = 500.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var start_position: Vector2 = global_position
@onready var world_manager = get_tree().get_first_node_in_group("world_manager")
@onready var start_world = world_manager.in_modern


func _ready():
	add_to_group("player")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = -jump_speed

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed

	move_and_slide()

	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	if not is_on_floor():
		if velocity.y < 0.0:
			sprite.play("jump")
		else:
			sprite.play("fall")
	elif not is_zero_approx(velocity.x):
		sprite.play("run")
	else:
		sprite.play("idle")

	if global_position.y > 1000:
		respawn()


# Check if player is stuck inside an object
func check_if_stuck():
	if test_move(global_transform, Vector2.ZERO):
		move_out_of_object()


# Move player towards spawn until no longer stuck
func move_out_of_object():
	var direction_to_spawn = (start_position - global_position).normalized()

	var distance := 0.0

	while test_move(global_transform, Vector2.ZERO) and distance < max_unstuck_distance:
		global_position += direction_to_spawn * unstuck_step
		distance += unstuck_step

	# If still stuck, respawn
	if test_move(global_transform, Vector2.ZERO):
		respawn()

	velocity = Vector2.ZERO


func respawn():
	global_position = start_position
	velocity = Vector2.ZERO

	world_manager.in_modern = start_world
	world_manager.update_worlds()
