extends CharacterBody2D

@export var speed: float = 100.0
@export var jump_speed: float = 350.0
@export var gravity: float = 980.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var start_position: Vector2 = global_position
@onready var world_manager = get_tree().get_first_node_in_group("world_manager")
@onready var start_world = world_manager.in_modern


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



func respawn():
	global_position = start_position
	velocity = Vector2.ZERO
	world_manager.in_modern = start_world
	world_manager.update_worlds()


func can_shift():
	return not test_move(global_transform, Vector2.ZERO)
