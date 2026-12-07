extends Button

var target_size := 1.0
var current_size := 0.0
var hover := false
var disappearing := false

const margin_cont_consts := [
	"margin_left",
	"margin_right",
	"margin_top",
	"margin_bottom",
]

@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var margin_container: MarginContainer = $MarginContainer


func _process(_delta: float) -> void:
	if not disappearing:
		current_size += (target_size - current_size)/30
	else:
		current_size += (current_size - target_size - 0.05)/30
		if current_size <= 0.0:
			self.queue_free()
	custom_minimum_size = 150 * Vector2.ONE * current_size
	@warning_ignore("narrowing_conversion")
	for constant in margin_cont_consts:
		@warning_ignore("narrowing_conversion")
		margin_container.add_theme_constant_override(constant, int(current_size * 20.0))
	custom_maximum_size = custom_minimum_size
	button_pressed = (ui.selected_threat == get_meta("Threat"))
	if hover == true:
		target_size = 1.2
	else:
		if ui.selected_threat != get_meta("Threat"):
			target_size = 1.0
		else:
			target_size = 1.2

func _on_mouse_entered() -> void:
	hover = true

func _on_mouse_exited() -> void:
	hover = false

func _on_button_down() -> void:
	ui.selected_threat = get_meta("Threat")
