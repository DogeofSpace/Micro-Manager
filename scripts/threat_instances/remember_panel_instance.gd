extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var button_1: Sprite2D = $Button1
@onready var button_2: Sprite2D = $Button2
@onready var button_3: Sprite2D = $Button3
@onready var base: Sprite2D = $Base
@onready var wrong_flash: AnimatedSprite2D = $WrongFlash

@onready var buttons := [
	button_1,
	button_2,
	button_3
]
var set_to_leave := false
var time_elapsed := 0.0
var sequence := []
var base_position := Vector2()
var position_offset := Vector2()
var removal_delay := 0.0
var flashing := false

func _ready() -> void:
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
		position.y += ((screen_size.y) - position.y)/20
	elif removal_delay == 0.0:
		position.y += (position.y - (screen_size.y-2))/20
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
	
	print(sequence)
	
	if time_elapsed < 1:
		show_button(-1)
	elif time_elapsed < 1.2:
		show_button(sequence[0])
	elif time_elapsed < 1.5:
		show_button(-1)
	elif time_elapsed < 1.7:
		show_button(sequence[1])
	elif time_elapsed < 2:
		show_button(-1)
	elif time_elapsed < 2.2:
		show_button(sequence[2])
	elif time_elapsed < 7:
		show_button(-1)
		position_offset = Vector2(randi_range(-10,10), randi_range(-5, 5)) * (time_elapsed - 2.2) / 5
	elif not set_to_leave and not flashing:
		position_offset = Vector2()
		wrong_flash.visible = true
		wrong_flash.play("Flash")
		flashing = true
	elif time_elapsed > 8 and not set_to_leave:
		wrong_flash.play("Dead")
		kill()
		set_to_leave = true
		removal_delay = 1.0
	
	base_position = position
	position += position_offset

func show_button(idx : int):
	for x in range(3):
		if x == idx and idx >= 0:
			buttons[x].visible = true
		else:
			buttons[x].visible = false

func kill():
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	removal_delay = 1.0
	ui.flash()
