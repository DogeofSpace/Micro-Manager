extends Node2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var patience_panel := preload("res://scenes/threats/patience_panel_instance.tscn")

func activate():
		ui_canvas.add_child(patience_panel.instantiate())
