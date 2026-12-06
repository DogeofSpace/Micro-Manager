extends Control

@onready var dark_overlay: ColorRect = $DarkOverlay
var overlay_alp := 0.0
var overlay = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	overlay_alp += (int(overlay)/3.0 - overlay_alp)/50
	dark_overlay.color.a = overlay_alp
