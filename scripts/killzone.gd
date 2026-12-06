extends Area2D

func _on_body_entered(body: Node2D) -> void:
	body.control = false

func _process(_delta: float) -> void:
	if get_parent().get_meta("Enabled") != 1:
		get_child(0).disabled = true
