extends Area2D

@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = get_parent().find_child("Threats")
@onready var ui: Control = $/root/Game/UICanvas/UI
var triggered := false

func _ready() -> void:
	threats.set_meta("Enabled", 1)

func _on_body_entered(_body: Node2D) -> void:
	player.control = false
	player.state = "Slide Kick"
	triggered = true
	threats.set_meta("Enabled", 0)
	player.find_child("Camera").limit_enabled = false
	ui.overlay = true
	ui.show_win_screen()

func _process(_delta: float) -> void:
	if triggered:
		player.approach_x(global_position.x)
