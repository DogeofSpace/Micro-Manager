extends Node2D

@onready var timer: Timer = $Timer
@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var mine := preload("res://scenes/threats/mine_instance.tscn")

func activate():
	for x in range(3):
		ui_canvas.add_child(mine.instantiate())
		timer.start()
		await timer.timeout
