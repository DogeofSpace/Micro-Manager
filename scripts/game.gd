extends Node2D

@onready var level: Node2D = $Level
@onready var player: CharacterBody2D = $Player

var current_level := 0
var levels := [
	preload("res://scenes/levels/level_0.tscn"),
	preload("res://scenes/levels/level_1.tscn"),
	preload("res://scenes/levels/level_2.tscn"),
	preload("res://scenes/levels/level_3.tscn"),
	preload("res://scenes/levels/level_4.tscn"),
	preload("res://scenes/levels/level_5.tscn"),
]
var current_threats := [
	
]

func _ready() -> void:
	load_level()

func load_level():
	if level.get_child_count():
		level.remove_child(level.get_child(0))
	level.add_child(levels.get(current_level).instantiate())
	level.get_child(0).find_child("Threats").set_meta("Enabled", 0)
	player.global_position = level.get_child(0).find_child("SpawnPoint").global_position
	player.control = 1
	player.camera.limit_enabled = true
