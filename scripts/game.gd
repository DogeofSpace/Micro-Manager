extends Node2D

@onready var level: Node2D = $Level

var current_level := 1
var levels := [
	preload("res://scenes/levels/level_1.tscn")
]

func _ready() -> void:
	level.add_child(levels.get(current_level - 1).instantiate())
