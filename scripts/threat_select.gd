extends Button
var target_size := 1.0
var current_size := 1.0
var hover := false
@onready var ui: Control = $/root/Game/UICanvas/UI

func _ready() -> void:
	pass # Replace with function body.

func _process(_delta: float) -> void:
	current_size += (target_size - current_size)/8
	custom_minimum_size = 150 * Vector2.ONE * current_size
	custom_maximum_size = custom_minimum_size
	button_pressed = (ui.selected_threat == get_meta("Threat"))
	if hover == true:
		target_size = 1.2
	else:
		if ui.selected_threat != get_meta("Threat"):
			target_size = 1.0
		else:
			target_size = 1.2

func _on_mouse_entered() -> void:
	hover = true

func _on_mouse_exited() -> void:
	hover = false

func _on_button_down() -> void:
	ui.selected_threat = get_meta("Threat")
