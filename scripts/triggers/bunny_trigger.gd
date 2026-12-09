extends Area2D

@onready var mines: Node2D = $"../Threats/Mines"

func _on_body_entered(_body: Node2D) -> void:
	mines.activate(true)
	self.queue_free()
