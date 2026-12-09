extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var threats: Node2D = $/root/Game/Level.get_child(0).find_child("Threats")
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var base: AnimatedSprite2D = $Base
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

func _ready() -> void:
	scale = Vector2()
	display = randi_range(0, 3)
	base.play(str(display))
	var unpicked_symbols := range(4)
	for x in range(4):
		var picked_symbol : int = unpicked_symbols.pick_random()
		symbols[x].play(str(picked_symbol))
		symbols[x].rotation_degrees = randi_range(0, 3) * 90
		unpicked_symbols.erase(picked_symbol)

func _process(delta: float) -> void:
	position = Vector2 (screen_size.x - 100, 100)
	
	if not threats.get_meta("Enabled"):
		set_to_leave = true
	
	if not set_to_leave:
		scale += (Vector2.ONE - scale) /20
	elif removal_delay == 0.0:
		scale += (scale - Vector2.ONE * 1.01) /20
		if scale.x <= 0:
			self.queue_free()
	else:
		removal_delay -= delta
		removal_delay = max(removal_delay, 0)
