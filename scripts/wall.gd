extends Node2D

@onready var player: CharacterBody2D = $/root/Game/Player

func _physics_process(delta: float) -> void:
	global_position.y = player.global_position.y
	var dist_to_player := player.global_position.x - global_position.x
	global_position.x += max(pow(abs(dist_to_player) / 32, 0.7), 0.01)



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == player:
		print("Yeah you dead")
