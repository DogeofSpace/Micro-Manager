extends Node2D

@onready var screen_size = get_viewport().get_visible_rect().size
@onready var player: CharacterBody2D = $/root/Game/Player
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var game: Node2D = $/root/Game

func _ready() -> void:
	scale = Vector2()

func _process(delta: float) -> void:
	scale += (Vector2.ONE - scale) /20 * delta * 120
	position = screen_size / 2 + Vector2(0, 150)



func _on_button_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if amber.just_shot():
		ui.flash()
		player.y_frozen = true
		player.control = false
		player.visible = false
		amber.disable()
		amber.visible = false
		game.deload_level()
		ui.credits()
		self.queue_free()
