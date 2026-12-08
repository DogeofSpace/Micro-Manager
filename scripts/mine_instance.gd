extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var start_pos : Vector2
var end_pos : Vector2
var rot_vel := randf_range(-1, 1)
var time_elapsed := 0.0

func _ready() -> void:
	rotation_degrees = randi_range(-180, 180)
	position = Vector2(screen_size.x + 100, randi_range(100, screen_size.y -100))
	end_pos = Vector2(screen_size.x - randi_range(100, 300), randi_range(200, screen_size.y -200))

func _process(delta: float) -> void:
	rotate(rot_vel*delta)
	rot_vel *= pow(0.3, delta)
	position += (end_pos - position) / 30
	time_elapsed += delta
	if time_elapsed < 2:
		animated_sprite.play("Idle")
	elif time_elapsed < 5:
		animated_sprite.play("Detonating")
		animated_sprite.speed_scale = 1 + (time_elapsed-2) / 3
	else:
		print("You Dead")


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if Input.is_action_just_pressed("Interact"):
		self.queue_free()
