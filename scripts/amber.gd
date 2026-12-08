extends Node2D

@onready var visuals: Node2D = $Visuals

var attached := false
var target_pos := Vector2()
var target_size := 1.0
var hover := false

func _process(_delta: float) -> void:
	if attached:
		target_pos = get_viewport().get_mouse_position()
		target_size = 1.0
	else:
		target_pos = Vector2.ONE * 104
		if hover:
			target_size = 1.1
		else:
			target_size = 1.0
	
	if hover and Input.is_action_just_pressed("Interact"):
		attached = not attached
	
	position += (target_pos - position) / 8
	visuals.scale += ((Vector2.ONE * target_size) - visuals.scale) / 8


func _on_area_mouse_entered() -> void:
	hover = true

func _on_area_mouse_exited() -> void:
	hover = false
