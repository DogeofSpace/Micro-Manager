extends Button
var target_size := 1.0
var current_size := 1.0

func _ready() -> void:
	pass # Replace with function body.

func _process(_delta: float) -> void:
	current_size += (target_size - current_size)/8
	custom_minimum_size = 150 * Vector2.ONE * current_size
	custom_maximum_size = custom_minimum_size


func _on_mouse_entered() -> void:
	target_size = 1.2

func _on_mouse_exited() -> void:
	target_size = 1.0
