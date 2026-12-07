extends Area2D

@onready var threats: Node2D = get_parent().find_child("Threats")

func _on_body_entered(_body: Node2D) -> void:
	threats.set_meta("Enabled", 1)
