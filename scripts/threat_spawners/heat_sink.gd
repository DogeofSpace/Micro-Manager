extends Node2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var heat_sink := preload("res://scenes/threats/heat_sink_instance.tscn")

var added := false

func _process(_delta: float) -> void:
	if added == true:
		return
	
	if get_parent().get_meta("Enabled"):
		added = true
		ui_canvas.add_child(heat_sink.instantiate())
