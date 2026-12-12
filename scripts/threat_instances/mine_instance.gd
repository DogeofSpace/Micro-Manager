extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var smoke_particles: GPUParticles2D = $"Smoke Particles"
@onready var area_2d: Area2D = $Area2D

@onready var sfx_whoosh: AudioStreamPlayer = $"Sfx Whoosh"
@onready var sfx_beep: AudioStreamPlayer = $"Sfx Beep"
@onready var sfx_explosion: AudioStreamPlayer = $"Sfx Explosion"

var start_pos : Vector2
var end_pos : Vector2
var rot_vel := randf_range(-1, 1)
var time_elapsed := 0.0
var harmless := false
var gone := false
var red := false

func _ready() -> void:
	sfx_whoosh.play()
	rotation_degrees = randi_range(-180, 180)
	position = Vector2(screen_size.x + 100, randi_range(100, screen_size.y -100))
	end_pos = Vector2(screen_size.x - randi_range(100, 300), randi_range(100, screen_size.y -100))

func _process(delta: float) -> void:
	if gone:
		return
	
	rotate(rot_vel*delta)
	rot_vel *= pow(0.4, delta)
	position += (end_pos - position) / 30
	
	if not threats.get_meta("Enabled"):
		vanish_in_a_puff_of_smoke()
	
	if harmless:
		animated_sprite.play("Chill")
		return
	
	time_elapsed += delta
	if time_elapsed < 2:
		animated_sprite.play("Idle")
	elif time_elapsed < 5:
		animated_sprite.play("Detonating")
		animated_sprite.speed_scale = 1 + (time_elapsed-2) / 3
		if animated_sprite.frame == 0 and not red:
			red = true
			sfx_beep.pitch_scale = 1 + (time_elapsed-2)
			sfx_beep.play()
		elif animated_sprite.frame == 1 and red:
			red = false
		
	else:
		if threats.get_meta("Enabled"):
			player.death()
			player.visible = false
			threats.set_meta("Enabled", 0)
		ui.flash()
		sfx_explosion.play()
		animated_sprite.queue_free()
		area_2d.queue_free()
		gone = true


func _on_area_2d_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.just_shot():
		vanish_in_a_puff_of_smoke()


func _on_smoke_particles_finished() -> void:
	self.queue_free()

func vanish_in_a_puff_of_smoke():
	animated_sprite.queue_free()
	area_2d.queue_free()
	smoke_particles.emitting = true
	gone = true


func _on_sfx_explosion_finished() -> void:
	self.queue_free()
