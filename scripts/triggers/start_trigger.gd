extends Area2D

@onready var threats: Node2D = get_parent().find_child("Threats")
@onready var threat_handler : Node 
@onready var music: AudioStreamPlayer = $/root/Game/Music
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var game: Node2D = $/root/Game

func _on_body_entered(_body: Node2D) -> void:
	threats.set_meta("Enabled", 1)
	threat_handler = threats.find_child("ThreatHandler", true, false)
	if game.current_level:
		music.play()
		ui.level_started()
	threat_handler.start_threat_arrival()
	self.queue_free()
