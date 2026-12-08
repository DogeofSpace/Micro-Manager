extends Node2D

@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = get_parent()
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var continue_override := false
var vert_offset := 0.0

func _physics_process(delta: float) -> void:
	var dist_to_player := player.global_position.x - global_position.x
	var move : float = max(pow(abs(dist_to_player) / 32, 0.7), 2)
	if get_parent().get_meta("Enabled") == 1 or continue_override:
		global_position.x += move
	elif not player.control:
		global_position.x -= move
	vert_offset += delta / 2
	print(vert_offset)
	animated_sprite.material.set_shader_parameter("offset", vert_offset)



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == player:
		player.visible = false
		player.death()
		threats.set_meta("Enabled", 0)
		continue_override = true
