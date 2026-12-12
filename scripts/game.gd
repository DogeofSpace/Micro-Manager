extends Node2D

@onready var level: Node2D = $Level
@onready var player: CharacterBody2D = $Player
@onready var background: TextureRect = $Background/Background
@onready var ui: Control = $UICanvas/UI

var current_level := 0
var levels := [
	preload("res://scenes/levels/level_0.tscn"),
	preload("res://scenes/levels/level_1.tscn"),
	preload("res://scenes/levels/level_2.tscn"),
	preload("res://scenes/levels/level_3.tscn"),
	preload("res://scenes/levels/level_4.tscn"),
	preload("res://scenes/levels/level_5.tscn"),
	preload("res://scenes/levels/level_6.tscn"),
]

var threats := [
	preload("res://scenes/threats/mines.tscn"),
	preload("res://scenes/threats/patience.tscn"),
	preload("res://scenes/threats/remember.tscn"),
	preload("res://scenes/threats/heat_sink.tscn"),
	preload("res://scenes/threats/keypad.tscn"),
	preload("res://scenes/threats/warning.tscn")
]
var current_threats := [
	
]

func _ready() -> void:
	player.camera.position.y = -300

func _process(_delta: float) -> void:
	if current_level == 6:
		var target_background_brightness : float = 0.9 - ((player.global_position.y + 372) * (0.5/300))
		if background.modulate.v > target_background_brightness:
			background.modulate.v = target_background_brightness
	else:
		background.modulate.v = 0.9

func load_level():
	if level.get_child_count():
		level.remove_child(level.get_child(0))
	level.add_child(levels.get(current_level).instantiate())
	var level_threats_node := level.get_child(0).find_child("Threats")
	level_threats_node.set_meta("Enabled", 0)
	level_threats_node.add_child(preload("res://scenes/threat_handler.tscn").instantiate())
	for threat in current_threats:
		if threat == 0:
			continue
		level_threats_node.add_child(threats[threat-1].instantiate())
	player.global_position = level.get_child(0).find_child("SpawnPoint").global_position
	player.control = 1
	player.camera.limit_enabled = true

func start_game(tut : bool):
	load_level()
	if not tut:
		player.global_position = level.get_child(0).find_child("End Trigger").global_position + Vector2(0, -150)
	player.control = true
	player.y_frozen = false
	player.cam_frozen = false
	player.state = "Slide Kick"
	ui.sfx_wind.play()

func deload_level():
	level.remove_child(level.get_child(0))

func reset():
	current_level = 0
	current_threats = []
	player.visible = true
	player.camera.position.y = -300
	player.cam_frozen = true
