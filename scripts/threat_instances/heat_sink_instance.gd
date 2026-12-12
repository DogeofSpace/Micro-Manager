extends Node2D

@onready var visuals: Node2D = $Visuals
@onready var base: Sprite2D = $Visuals/Base
@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var arrow_pivot: Node2D = $Visuals/ArrowPivot
@onready var lever: AnimatedSprite2D = $Visuals/Lever
@onready var smoke_particles: GPUParticles2D = $"Smoke Particles"
@onready var smoke_particles_2: GPUParticles2D = $"Smoke Particles2"

@onready var sfx_lever: AudioStreamPlayer = $"Sfx Lever"
@onready var sfx_steam: AudioStreamPlayer = $"Sfx Steam"
@onready var sfx_steam_strong: AudioStreamPlayer = $"Sfx Steam Strong"

var time_since_pull := 0.0
var set_to_leave := false
var removal_delay := 0.0
var gone := false
var sprite_scale := 0.0


func _process(delta: float) -> void:
	if position != screen_size:
		position = screen_size
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
	
	if time_since_pull < 0.5:
		lever.play("Pull")
		pass
	else:
		lever.play("Idle")
	
	visuals.scale = Vector2.ONE * sprite_scale
	if not set_to_leave:
		sprite_scale += (1 - sprite_scale) /20 * delta * 120
		arrow_pivot.rotation_degrees +=  (time_since_pull * 4.5 - arrow_pivot.rotation_degrees)/8
	elif removal_delay == 0.0:
		sprite_scale += (sprite_scale - 1.01) /20 * delta * 120
		arrow_pivot.rotation_degrees += 10
		if sprite_scale <= 0:
			visuals.visible = false
			smoke_particles.emitting = false
			smoke_particles_2.emitting = false
			gone = true
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
		arrow_pivot.rotation_degrees += 10
	
	if time_since_pull > 20 and not set_to_leave:
		kill()
	
	time_since_pull += delta
	


func kill():
	smoke_particles.explosiveness = 0.25
	smoke_particles.amount = 100
	smoke_particles.emitting = true
	sfx_steam_strong.play()
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	removal_delay = 1
	ui.flash()


func _on_lever_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.just_shot() and not gone:
		time_since_pull = 0.0
		if not smoke_particles.emitting:
			smoke_particles.emitting = true
		else:
			smoke_particles_2.emitting = true
		sfx_lever.play()
		sfx_steam.play()

func _on_sfx_steam_strong_finished() -> void:
	if gone:
		self.queue_free()
