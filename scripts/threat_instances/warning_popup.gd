extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI

@onready var sfx_bounce: AudioStreamPlayer = $"Sfx Bounce"
@onready var sfx_warning: AudioStreamPlayer = $"Sfx Warning"

var time_elapsed := 0.0
var activation_time := randf_range(5.0, 10.0)
var activated := false
var set_to_leave := false
var removal_delay := 0.0
var boundaries := Vector2(128 + 10, 64 + 10)
var movement_dir := Vector2(randi_range(0, 1) * 2 - 1, randi_range(0, 1) * 2 - 1)

func _ready() -> void:
	position = Vector2(randf_range(boundaries.x, screen_size.x - boundaries.x), randf_range(boundaries.y, screen_size.y - boundaries.y))

func _process(delta: float) -> void:
	time_elapsed += delta
	screen_size = get_viewport().get_visible_rect().size
	var speed = 150
	if activated:
		speed = 400
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
	
	if not activated and time_elapsed > activation_time:
		time_elapsed = 0
		activated = true
		sfx_warning.play()
	
	if activated:
		sprite.play("Flashing")
		sprite.speed_scale = 1 + time_elapsed/10
	else:
		if set_to_leave:
			sprite.play("Sad")
		else:
			sprite.play("Chill")
	
	if not set_to_leave:
		position += movement_dir * speed * delta
		bounce()
		if activated and time_elapsed > 5.0:
			kill()
	elif removal_delay == 0.0:
		scale += (scale - Vector2.ONE * 1.05) /20 * delta * 120
		if scale.x <= 0:
			self.queue_free()
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)

func bounce():
	if position.x < boundaries.x:
		sfx_bounce.play()
		position.x = boundaries.x
		movement_dir.x = 1
	if position.x > screen_size.x - boundaries.x:
		sfx_bounce.play()
		position.x = screen_size.x - boundaries.x
		movement_dir.x = -1
	if position.y < boundaries.y:
		sfx_bounce.play()
		position.y = boundaries.y
		movement_dir.y = 1
	if position.y > screen_size.y - boundaries.y:
		sfx_bounce.play()
		position.y = screen_size.y - boundaries.y
		movement_dir.y = -1

func kill():
	sfx_warning.stop()
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	removal_delay = 1
	ui.flash()

func _on_popup_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.just_shot():
		if activated:
			sfx_warning.stop()
			set_to_leave = true
		else:
			kill()
