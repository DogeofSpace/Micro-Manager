extends Area2D

@onready var threats: Node2D = get_parent()
@onready var ui: Control = $/root/Game/UICanvas/UI

func _on_body_entered(body: Node2D) -> void:
	body.control = false
	body.y_frozen = true
	threats.set_meta("Enabled", 0)
	ui.overlay = true

func _process(_delta: float) -> void:
	if get_parent().get_meta("Enabled") != 1:
		get_child(0).disabled = true
