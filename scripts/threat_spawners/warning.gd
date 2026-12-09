extends Node2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var popup := preload("res://scenes/threats/warning_popup.tscn")

func activate():
		ui_canvas.add_child(popup.instantiate())
