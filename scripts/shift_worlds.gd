extends Node2D

@onready var modern = $Modern
@onready var retro = $Retro
@onready var modern_music = $ModernMusic
@onready var retro_music = $RetroMusic

@onready var player = get_tree().get_first_node_in_group("player")

var in_modern = true

func _ready():
	update_worlds()
	modern_music.play()
	retro_music.play()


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
	
	$Modern/Modern_foreground.enabled = in_modern
	$Modern/Modern_background.enabled = in_modern
	$Retro/Retro_foreground.enabled = not in_modern
	$Retro/Retro_background.enabled = not in_modern

	player.set_world_visuals(in_modern)
	get_tree().call_group(&"era_visuals", &"set_world_visuals", in_modern)
	
	modern_music.volume_db = 0.0 if in_modern else -INF
	retro_music.volume_db = -INF if in_modern else 0.0
