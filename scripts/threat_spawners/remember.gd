extends Node2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var remember_panel := preload("res://scenes/threats/remember_panel_instance.tscn")

func activate():
		ui_canvas.add_child(remember_panel.instantiate())
