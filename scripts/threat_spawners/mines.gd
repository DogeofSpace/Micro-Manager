extends Node2D

@onready var timer: Timer = $Timer
@onready var ui_canvas: CanvasLayer = $/root/Game/UICanvas

var mine := preload("res://scenes/threats/mine_instance.tscn")

func activate(harmless: bool = false):
	for x in range(3):
		var mine_instance := mine.instantiate()
		if harmless:
			mine_instance.harmless = true
		ui_canvas.call_deferred("add_child", mine_instance)
		timer.start()
		await timer.timeout
