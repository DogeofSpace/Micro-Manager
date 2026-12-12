extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var base: AnimatedSprite2D = $Base

@onready var sfx_ding: AudioStreamPlayer = $"Sfx Ding"
@onready var sfx_tick: AudioStreamPlayer = $"Sfx Tick"
@onready var sfx_toll: AudioStreamPlayer = $"Sfx Toll"
@onready var sfx_press: AudioStreamPlayer = $"Sfx Press"

@onready var button_downs := [
	$ButtonDown1,
	$ButtonDown2,
	$ButtonDown3,
	$ButtonDown4
]
@onready var symbols := [
	$Symbol1,
	$Symbol2,
	$Symbol3,
	$Symbol4
]


var set_to_leave := false
var removal_delay := 0.0
var display : int
var time_elapsed := 0.0
var time_to_next_tick := 0.5
var tick_parity := -1
var button_symbols := []

func _ready() -> void:
	position = Vector2 (screen_size.x - 100, 100)
	sfx_ding.play()
	rotation_degrees = 90
	scale = Vector2()
	display = randi_range(0, 3)
	base.play(str(display + 1))
	var unpicked_symbols := range(4)
	for x in range(4):
		var picked_symbol : int = unpicked_symbols.pick_random()
		symbols[x].play(str(picked_symbol + 1))
		symbols[x].rotation_degrees = randi_range(0, 3) * 90
		button_symbols.append(picked_symbol)
		unpicked_symbols.erase(picked_symbol)

func _process(delta: float) -> void:
	time_elapsed += delta
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
	
	if not set_to_leave:
		scale += (Vector2.ONE - scale) /20 * delta * 120
		rotation_degrees += rotation_degrees/-20 * delta * 120
	elif removal_delay == 0.0:
		scale += (scale - Vector2.ONE * 1.01) /20 * delta * 120
		rotation_degrees += (rotation_degrees + 5)/20 * delta * 120
		if scale.x <= 0:
			visible = false
			scale = Vector2()
			if not sfx_toll.playing:
				self.queue_free()
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
	
	if set_to_leave:
		return
	
	if time_elapsed > 8:
		kill()
		sfx_toll.play()
	elif time_elapsed > 1.5:
		time_to_next_tick -= delta
		if time_to_next_tick <= 0:
			time_to_next_tick = 0.5 / ((time_elapsed - 1.5)/6 + 1)
			sfx_tick.pitch_scale = 0.9 - (0.1 * int(tick_parity))
			sfx_tick.play()
			rotation_degrees = 5 * tick_parity
			tick_parity *= -1


func _on_button_area_1_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(1)

func _on_button_area_2_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(2)

func _on_button_area_3_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(3)

func _on_button_area_4_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	respond_to_click(4)

func kill():
	player.death()
	player.visible = false
	threats.set_meta("Enabled", 0)
	rotation = 0
	removal_delay = 1
	ui.flash()

func respond_to_click(idx : int):
	if amber.just_shot() and time_elapsed < 8:
		button_downs[idx - 1].visible = true
		sfx_press.play()
		if button_symbols[idx - 1] == display:
			set_to_leave = true
		else:
			time_elapsed = 8


func _on_sfx_toll_finished() -> void:
	self.queue_free()
