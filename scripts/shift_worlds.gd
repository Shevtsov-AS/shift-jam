extends Node2D

@onready var modern = $Modern
@onready var retro = $Retro
@onready var modern_music = $ModernMusic
@onready var retro_music = $RetroMusic

@onready var player = get_tree().get_first_node_in_group("player")

var in_modern = true
var modern_time := 0.0
var retro_time := 0.0


func _ready():
	update_worlds()


func _enter_tree():
	add_to_group("world_manager")


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SHIFT:
			shift_world()


func shift_world():
	in_modern = !in_modern
	update_worlds()

	# Check if player is stuck after shifting
	if player:
		player.check_if_stuck()


func update_worlds():
	modern.visible = in_modern
	retro.visible = !in_modern

	modern.process_mode = Node.PROCESS_MODE_INHERIT if in_modern else Node.PROCESS_MODE_DISABLED
	retro.process_mode = Node.PROCESS_MODE_DISABLED if in_modern else Node.PROCESS_MODE_INHERIT

	if in_modern:
		retro_time = retro_music.get_playback_position()
		retro_music.stop()
		modern_music.play(modern_time)
	else:
		modern_time = modern_music.get_playback_position()
		modern_music.stop()
		retro_music.play(retro_time)
