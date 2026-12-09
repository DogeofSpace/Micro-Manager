extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER

var start_pos : Vector2
var end_pos : Vector2
var rot_vel := randf_range(-1, 1)
var time_elapsed := 0.0
var harmless := false

func _ready() -> void:
	rotation_degrees = randi_range(-180, 180)
	position = Vector2(screen_size.x + 100, randi_range(100, screen_size.y -100))
	end_pos = Vector2(screen_size.x - randi_range(100, 300), randi_range(100, screen_size.y -100))

func _process(delta: float) -> void:
	rotate(rot_vel*delta)
	rot_vel *= pow(0.4, delta)
	position += (end_pos - position) / 30
	
	if not threats.get_meta("Enabled") and not player.dead:
		self.queue_free()
	
	if harmless:
		animated_sprite.play("Chill")
		return
	
	time_elapsed += delta
	if time_elapsed < 2:
		animated_sprite.play("Idle")
	elif time_elapsed < 5:
		animated_sprite.play("Detonating")
		animated_sprite.speed_scale = 1 + (time_elapsed-2) / 3
	else:
		if threats.get_meta("Enabled"):
			player.death()
			player.visible = false
			threats.set_meta("Enabled", 0)
		ui.flash()
		self.queue_free()


func _on_area_2d_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.time_since_shoot < 0.1:
		self.queue_free()
