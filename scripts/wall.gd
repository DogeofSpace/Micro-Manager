extends Node2D

@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = get_parent()

var continue_override := false

func _physics_process(_delta: float) -> void:
	global_position.y += (player.global_position.y - global_position.y) / 8
	var dist_to_player := player.global_position.x - global_position.x
	var move : float = max(pow(abs(dist_to_player) / 32, 0.7), 2)
	if get_parent().get_meta("Enabled") == 1 or continue_override:
		global_position.x += move
	elif not player.control:
		global_position.x -= move



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == player:
		player.visible = false
		player.death()
		threats.set_meta("Enabled", 0)
		continue_override = true
