extends Control

const DESIGN_SIZE := Vector2(384, 216)

@onready var frame: Control = get_parent() as Control


func _ready() -> void:
	size = DESIGN_SIZE
	frame.resized.connect(_fit)
	_fit()


func _fit() -> void:
	var factor := minf(frame.size.x / DESIGN_SIZE.x, frame.size.y / DESIGN_SIZE.y)
	if factor <= 0.0:
		return
	scale = Vector2(factor, factor)
	position = ((frame.size - DESIGN_SIZE * factor) * 0.5).round()
