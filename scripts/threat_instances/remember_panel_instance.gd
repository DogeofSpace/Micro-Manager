extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var base: Sprite2D = $Base
@onready var wrong_flash: AnimatedSprite2D = $WrongFlash

@onready var button_sfx := [
	$"Sfx Button 1",
	$"Sfx Button 2",
	$"Sfx Button 3",
]

@onready var sfx_whoosh: AudioStreamPlayer = $"Sfx Whoosh"
@onready var sfx_fail: AudioStreamPlayer = $"Sfx Fail"

@onready var buttons := [
	$Button1,
	$Button2,
	$Button3
]
var set_to_leave := false
var time_elapsed := 0.0
var sequence := []
var base_position := Vector2()
var position_offset := Vector2()
var removal_delay := 0.0
var flashing := false
var sequence_step := 0
var light_step := 1
var button_illumination := [
	0.0,
	0.0,
	0.0
]

func _ready() -> void:
	sfx_whoosh.play()
	position = Vector2(screen_size.x/2, screen_size.y + 200)
	base_position = position
	var not_picked := range(3)
	for x in range(3):
		var picked : int = not_picked.pick_random()
		sequence.append(picked)
		not_picked.erase(picked)

func _process(delta: float) -> void:
	position = base_position
	time_elapsed += delta
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
	
	if not set_to_leave:
		position.y += ((screen_size.y) - position.y)/20 * delta * 120
	elif removal_delay == 0.0:
		position.y += (position.y - (screen_size.y-2))/20 * delta * 120
		if position.y > screen_size.y + 200:
			self.queue_free()
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
	
	if time_elapsed > 1.5 and light_step == 1:
		light_step = 2
		button_illumination[sequence[0]] = 0.2
		button_sfx[sequence[0]].play()
	if time_elapsed > 2 and light_step == 2:
		light_step = 3
		button_illumination[sequence[1]] = 0.2
		button_sfx[sequence[1]].play()
	if time_elapsed > 2.5 and light_step == 3:
		light_step = 4
		button_illumination[sequence[2]] = 0.2
		button_sfx[sequence[2]].play()
	
	for x in range(3):
		if button_illumination[x] > 0:
			buttons[x].visible = true
		else:
			buttons[x].visible = false
		button_illumination[x] -= delta
	
	if time_elapsed > 3 and not set_to_leave:
		if time_elapsed < 7:
			position_offset = Vector2(randi_range(-10,10), randi_range(-5, 5)) * (time_elapsed - 3) / 5
		elif not flashing:
			button_illumination = [0, 0, 0]
			position_offset = Vector2()
			wrong_flash.visible = true
			sfx_fail.play()
			wrong_flash.play("Flash")
			flashing = true
		elif time_elapsed > 8:
			sfx_fail.stop()
			wrong_flash.play("Dead")
			kill()
			set_to_leave = true
			removal_delay = 1.0
	
	base_position = position
	position += position_offset


func kill():
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	removal_delay = 1.0
	ui.flash()



func _on_button_1_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(0)


func _on_button_2_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(1)


func _on_button_3_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(2)

func respond_to_click(idx : int):
	if amber.just_shot() and time_elapsed < 7:
		if button_illumination[idx] > 0:
			return
		button_illumination[idx] = 0.2
		button_sfx[idx].play()
		if idx == sequence[sequence_step]:
			if sequence_step < 2:
				sequence_step += 1
			else:
				set_to_leave = true
		else:
			time_elapsed = 7
