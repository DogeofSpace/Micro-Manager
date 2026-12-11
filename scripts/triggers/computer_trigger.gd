extends Area2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas
var shutdown := preload("res://scenes/shutdown_button.tscn")

func _on_body_entered(_body: Node2D) -> void:
	ui_canvas.call_deferred("add_child", shutdown.instantiate())
	self.queue_free()
	#OMG THAT'S LIKE THE THING
