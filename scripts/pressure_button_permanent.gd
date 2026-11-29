
class_name PressureButtonPermanent
extends Node2D

signal button_pressed

@export var modern_frames: SpriteFrames = preload(
	"res://assets/sprites/button/modern_sprite_frames.tres"
)

@export var retro_frames: SpriteFrames = preload(
	"res://assets/sprites/button/retro_sprite_frames.tres"
)

@onready var top_sprite: AnimatedSprite2D = $TopSprite
@onready var bottom_sprite: AnimatedSprite2D = $BottomSprite
@onready var detection_area: Area2D = $DetectionArea

var is_pressed := false
var is_modern := true

var overlapping_objects: Array[Node2D] = []


func _ready() -> void:
	add_to_group(&"era_visuals")

	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)

	set_world_visuals(true)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D or body is RigidBody2D:
		if not overlapping_objects.has(body):
			overlapping_objects.append(body)

			if not is_pressed:
				is_pressed = true
				update_button()
				button_pressed.emit()


func _on_body_exited(body: Node2D) -> void:
	overlapping_objects.erase(body)


func update_button() -> void:
	if is_modern:
		top_sprite.frame = 0
		top_sprite.visible = not is_pressed
		bottom_sprite.frame = 2 if is_pressed else 1
	else:
		top_sprite.frame = 0
		top_sprite.visible = not is_pressed
		bottom_sprite.frame = 2 if is_pressed else 1


func set_world_visuals(in_modern: bool) -> void:
	is_modern = in_modern

	top_sprite.sprite_frames = modern_frames if is_modern else retro_frames
	bottom_sprite.sprite_frames = modern_frames if is_modern else retro_frames

	update_button()
