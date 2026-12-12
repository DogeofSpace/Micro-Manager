extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var button_pressed: Sprite2D = $ButtonPressed
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI

@onready var sfx_beep: AudioStreamPlayer = $"Sfx Beep"
@onready var sfx_start: AudioStreamPlayer = $"Sfx Start"
@onready var sfx_now: AudioStreamPlayer = $"Sfx Now"
@onready var sfx_press: AudioStreamPlayer = $"Sfx Press"

var removal_delay := 0.0
var time_elapsed := 0.0
var activated := false
var set_to_leave := false
var beeps := 0

func _ready() -> void:
	sfx_start.play()
	position = Vector2(screen_size.x/2, -100)
	animated_sprite.play("Ready")

func _process(delta: float) -> void:
	time_elapsed += delta
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
		sfx_now.stop()
	
	if not set_to_leave:
		position.y += (60 - position.y)/20 * delta * 120
		if animated_sprite.animation == "Countdown" and not animated_sprite.is_playing() and activated:
			kill()
	elif removal_delay == 0.0:
		position.y += (position.y - 63)/20 * delta * 120
		if position.y < -200:
			self.queue_free()
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
	
	if time_elapsed > 1.5 and not activated and not set_to_leave:
		animated_sprite.play("Countdown")
		activated = true
	
	if beeps <= animated_sprite.frame and activated and not set_to_leave:
		if animated_sprite.frame == 3:
			sfx_now.play()
		else:
			sfx_beep.play()
		beeps += 1
	
	

func _on_area_2d_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.just_shot():
		button_pressed.visible = true
		sfx_press.play()
		if animated_sprite.frame == 3:
			set_to_leave = true
			sfx_now.stop()
		else:
			kill()

func kill():
	sfx_beep.pitch_scale = 0.5
	sfx_beep.play()
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	animated_sprite.play("Oops")
	removal_delay = 1
	ui.flash()
