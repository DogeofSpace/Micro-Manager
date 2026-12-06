extends Control

@onready var dark_overlay: ColorRect = $DarkOverlay
@onready var margin_container: MarginContainer = $MarginContainer
@onready var ui_fade: AnimationPlayer = $UIFade

var overlay_alp := 0.0
var overlay = false

func _ready() -> void:
	margin_container.visible = false

func _process(_delta: float) -> void:
	
	overlay_alp += (int(overlay)/3.0 - overlay_alp)/50
	dark_overlay.color.a = overlay_alp
	if overlay:
		dark_overlay.visible = true
		if not margin_container.visible:
			ui_fade.play("Death")
			ui_fade.seek(0)
			margin_container.visible = true
	else:
		dark_overlay.visible = false


func _on_restart_button_button_down() -> void:
	get_tree().reload_current_scene()
