extends CharacterBody2D

@onready var camera: Camera2D = $Camera
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var slide_cast: RayCast2D = $SlideCast
@onready var ui: Control = $/root/Game/UICanvas/UI

@onready var sfx_death: AudioStreamPlayer = $"Sfx Death"
@onready var sfx_jump: AudioStreamPlayer = $"Sfx Jump"
@onready var sfx_slide_start: AudioStreamPlayer = $"Sfx Slide Start"
@onready var sfx_slide_loop: AudioStreamPlayer = $"Sfx Slide Loop"
@onready var sfx_slide_kick: AudioStreamPlayer = $"Sfx Slide Kick"
@onready var sfx_step: AudioStreamPlayer = $"Sfx Step"
@onready var sfx_dive: AudioStreamPlayer = $"Sfx Dive"

const MAX_SPEED = 1000.0
const JUMP_VELOCITY = -400.0
var facing_direction := 1
var state := "Idle"
var time_since_jump := 999.9
var control := false
var y_frozen := true
var cam_frozen := true
var dead := false
var time_to_next_step := 1.0

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	time_since_jump += delta
	
	if Input.is_action_just_pressed("Jump") and is_on_floor() and control:
		time_since_jump = 0
		if (state == "Slide") or (state == "Slide Kick"):
			state = "Slide Kick"
			velocity.y = JUMP_VELOCITY
			velocity.x += 10
			velocity.x *= 1.1
			sfx_slide_kick.play()
		else:
			velocity.y = JUMP_VELOCITY - pow(abs(velocity.x) / 2, 0.8)
			sfx_jump.play()
	
	var direction := Input.get_axis("Move Left", "Move Right") * int(control)
	if abs(velocity.x) < 50:
		velocity.x = direction * 50
	elif abs(velocity.x) < 200:
		velocity.x += direction
	if is_on_floor():
		if (Input.is_action_just_pressed("Slide") or (Input.is_action_pressed("Slide") and state != "Slide")) and control:
			boost(300)
			sfx_slide_start.play()
		
		if (Input.is_action_pressed("Slide") or slide_cast.is_colliding()) and control:
			if not time_since_jump < 0.1:
				state = "Slide"
			set_hit_smol()
			velocity.x /= 1.005
		else:
			state = ""
			set_hit_norm()
		
		if state == "":
			if direction * velocity.x > 0 and abs(velocity.x) > 50:
				velocity.x += direction * 5
				velocity.x /= 1.01
				state = "Run"
			else:
				state = "Idle"
				velocity.x /= 1.1
				velocity.x += direction * 5
	else:
		if not (state == "Slide" and Input.is_action_pressed("Slide")):
			if not direction * velocity.x > 0:
				velocity.x /= 1.05
				velocity.x += direction * 2
			if state != "Slide Kick" and state != "Dive":
				state = "Jump"
				if Input.is_action_just_pressed("Slide") and control:
					state = "Dive"
					velocity.y = -50
					sfx_dive.play()
					boost(400)
	
	if is_on_floor() and state == "Slide":
		if not sfx_slide_loop.playing:
			sfx_slide_loop.play()
	else:
		sfx_slide_loop.stop()
	
	sfx_slide_loop.pitch_scale = max(abs(velocity.x)/300, 0.01)
	sfx_slide_loop.volume_linear = abs(velocity.x)/2000
	
	if state == "Dive":
		set_hit_smol()
	velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)
	velocity.y = min(velocity.y, 1000)
	#print(state)
	if y_frozen:
		velocity.y = 0
	move_and_slide()
	
	if not cam_frozen:
		camera.position += ((velocity  * Vector2(2, 1)/10) - camera.position)/20 * delta * 120
	animated_sprite.play(state)
	if state == "Run":
		animated_sprite.speed_scale = abs(velocity.x / 100)
		time_to_next_step -= delta * abs(velocity.x) / 50
		if time_to_next_step <= 0.0:
			time_to_next_step = 1
			sfx_step.pitch_scale = randf_range(0.95, 1.05)
			sfx_step.play()
	else:
		animated_sprite.speed_scale = 1
	
	if direction:
		facing_direction = int(direction)
		animated_sprite.flip_h = direction < 1
	
	if global_position.y > 1000 and not control:
		global_position.y -= 128
	

func boost(power: int):
	if facing_direction > 0 and velocity.x < power:
		velocity.x = power
	elif facing_direction < 0 and velocity.x > -power:
		velocity.x = -power

func approach_x(x : float, delta : float):
	global_position.x += (x - global_position.x)/30 * delta * 120

func death():
	dead = true
	control = false
	y_frozen = true
	sfx_death.play()
	ui.show_death_screen()

func set_hit_smol():
	collision_shape.shape.size.y = 25
	collision_shape.position.y = -12.5

func set_hit_norm():
	collision_shape.shape.size.y = 50
	collision_shape.position.y = -25
