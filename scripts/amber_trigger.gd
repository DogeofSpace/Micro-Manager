extends Area2D

@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER


func _on_body_entered(body: Node2D) -> void:
	amber.enabled = true
