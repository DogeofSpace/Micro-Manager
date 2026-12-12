extends Area2D


@onready var menu_music: AudioStreamPlayer = $"/root/Game/Menu Music"
@onready var music: AudioStreamPlayer = $/root/Game/Music
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = get_parent().find_child("Threats")
@onready var ui: Control = $/root/Game/UICanvas/UI
var triggered := false

func _on_body_entered(_body: Node2D) -> void:
	player.control = false
	player.state = "Slide Kick"
	triggered = true
	threats.set_meta("Enabled", 0)
	player.camera.limit_enabled = false
	ui.overlay = true
	ui.show_win_screen()
	menu_music.stop()
	music.stop()

func _process(delta: float) -> void:
	if triggered:
		player.approach_x(global_position.x, delta)
