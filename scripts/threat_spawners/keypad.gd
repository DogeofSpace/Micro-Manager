extends Node2D

@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var keypad := preload("res://scenes/threats/keypad_instance.tscn")

func activate():
		ui_canvas.add_child(keypad.instantiate())
