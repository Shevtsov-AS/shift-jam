extends Node2D

@onready var modern = $Modern
@onready var retro = $Retro

var in_modern = true

func _ready():
	update_worlds()


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SHIFT:
			shift_world()


func shift_world():
	in_modern = !in_modern
	update_worlds()


func update_worlds():
	modern.visible = in_modern
	retro.visible = !in_modern

	modern.process_mode = Node.PROCESS_MODE_INHERIT if in_modern else Node.PROCESS_MODE_DISABLED
	retro.process_mode = Node.PROCESS_MODE_DISABLED if in_modern else Node.PROCESS_MODE_INHERIT
