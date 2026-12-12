extends Node2D

@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = get_parent()
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var noise: AudioStreamPlayer = $Noise

var continue_override := false
var vert_offset := 0.0

func _ready() -> void:
	noise.volume_linear = 0

func _physics_process(delta: float) -> void:
	var dist_to_player := player.global_position.x - global_position.x
	var move : float = max(pow(abs(dist_to_player) / 32, 0.7), 2)
	if get_parent().get_meta("Enabled") == 1 or continue_override:
		global_position.x += move * delta * 60
	elif not player.control:
		global_position.x -= move * delta * 60
	vert_offset += delta / 2
	animated_sprite.material.set_shader_parameter("offset", vert_offset)
	if dist_to_player > 0:
		ui.set_noise_fade((300 - dist_to_player) / 300)
		noise.volume_linear = max((250 - dist_to_player) / 300, 0)
	else:
		ui.set_noise_fade(0)
		noise.volume_linear = 0



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == player:
		player.visible = false
		player.death()
		threats.set_meta("Enabled", 0)
		continue_override = true
