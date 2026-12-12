extends Node2D

@onready var visuals: Node2D = $Visuals
@onready var amber_ray: Line2D = $AmberRay
@onready var battery: AnimatedSprite2D = $Visuals/Battery
@onready var face: AnimatedSprite2D = $Visuals/Face
@onready var port_sprite: TextureRect = $"../AMBERPort/PortSprite"
@onready var amber_spark: AnimatedSprite2D = $AmberSpark

@onready var sfx_shoot: AudioStreamPlayer = $"Sfx Shoot"
@onready var sfx_connect: AudioStreamPlayer = $"Sfx Connect"
@onready var sfx_activate: AudioStreamPlayer = $"Sfx Activate"

var attached := false
var target_pos := Vector2()
var target_size := 1.0
var hover := false
var port_hover := true
var energy := 7
var time_to_charge := 1.0
var state := "Eepy"
var time_since_shoot := 999.9
var time_since_awake := 999.9
var enabled := false
var entire_scale := 0.0
var mouse_pos : Vector2

func _process(delta: float) -> void:
	
	time_since_awake += delta
	time_since_shoot += delta
	mouse_pos = get_viewport().get_mouse_position()
	
	if attached:
		if time_since_awake < 0.3:
			state = "Awake"
		elif energy:
			state = "Idle"
		else:
			state = "Eepy"
		target_pos.x = 104
		target_pos.y = mouse_pos.y/3 + 300
		target_size = 1.0
		if not port_hover:
			amber_ray.visible = true
			amber_spark.visible = true
			set_ray_pos(delta)
			amber_spark.rotate(delta * 3)
			if energy:
				amber_ray.width += (7 - amber_ray.width)/20 * delta * 120
				amber_spark.scale += (Vector2.ONE * 3.0 - amber_spark.scale) / 30 * delta * 120
			else:
				power_down_ray(delta)
			
			if Input.is_action_just_pressed("Interact"):
				shoot()
		else:
			power_down_ray(delta)
			set_ray_pos(delta)
	else:
		amber_ray.visible = false
		amber_spark.visible = false
		target_pos = Vector2.ONE * 104
		if hover and enabled:
			target_size = 1.1
		else:
			target_size = 1.0
		
		if time_to_charge <= 0:
			if energy < 7:
				energy += 1
				time_to_charge = 1.0
		else:
			time_to_charge -= delta
		
		state = "Eepy"
	
	if time_since_shoot < 0.15:
		state = "Attack"
	
	battery.play(str(energy))
	
	if hover and Input.is_action_just_pressed("Interact") and not attached and enabled:
		attached = true
		sfx_activate.play()
		if energy < 7:
			time_since_awake = 0.0
	elif attached and port_hover and Input.is_action_just_pressed("Interact") and enabled:
		attached = false
		sfx_connect.play()
		time_to_charge = 1.0
	
	position += (target_pos - position) / 8 * delta * 120
	visuals.scale += ((Vector2.ONE * target_size) - visuals.scale) / 8
	if enabled:
		entire_scale += (1 - entire_scale) / 20 * delta * 120
		visible = true
		port_sprite.visible = true
	else:
		if entire_scale > 0:
			entire_scale += (entire_scale - 1.05) / 20 * delta * 120
		else:
			entire_scale = 0.0
			visible = false
			port_sprite.visible = false
	scale = Vector2.ONE * entire_scale
	port_sprite.offset_transform_scale = Vector2.ONE * entire_scale
	face.play(state)
	

func shoot():
	if not energy:
		return
	
	time_since_shoot = 0.0
	energy -= 1
	amber_ray.default_color.s = 0.01
	amber_ray.width = 15
	amber_spark.scale = Vector2.ONE * 6.0
	var shoot_particles_inst := preload("res://scenes/particles/shoot_particles.tscn").instantiate()
	add_child(shoot_particles_inst)
	shoot_particles_inst.position = mouse_pos - position
	shoot_particles_inst.play()
	sfx_shoot.play()

func disable():
	energy = 7
	attached = false
	enabled = false

func enable():
	enabled = true

func _on_area_mouse_entered() -> void:
	hover = true

func _on_area_mouse_exited() -> void:
	hover = false

func _on_port_area_mouse_entered() -> void:
	port_hover = true

func _on_port_area_mouse_exited() -> void:
	port_hover = false

func just_shot():
	if attached and (energy > 0 or time_since_shoot < 0.1) and Input.is_action_just_pressed("Interact"):
		return true
	else:
		return false 

func set_ray_pos(delta):
	amber_spark.position = mouse_pos - position
	var ray_points := amber_ray.points
	ray_points[1] = mouse_pos - position
	amber_ray.points = ray_points
	amber_ray.default_color.s += (0.85 - amber_ray.default_color.s)/20 * delta * 120

func power_down_ray(delta : float):
	amber_ray.width += (0 - amber_ray.width)/20 * delta * 120
	amber_spark.scale += (- amber_spark.scale) / 30 * delta * 120
