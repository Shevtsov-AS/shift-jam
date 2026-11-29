class_name PushCube
extends CharacterBody2D

@export var gravity: float = 980.0
@export var push_speed: float = 55.0
@export var modern_frames: SpriteFrames
@export var retro_frames: SpriteFrames

@onready var cube_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group(&"era_visuals")
	set_world_visuals(true)

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	move_and_slide()

func push(direction: float, delta: float) -> void:
	move_and_collide(Vector2(direction * push_speed * delta, 0.0))

func set_world_visuals(in_modern: bool) -> void:
	cube_sprite.sprite_frames = modern_frames if in_modern else retro_frames
	cube_sprite.play(&"default")
