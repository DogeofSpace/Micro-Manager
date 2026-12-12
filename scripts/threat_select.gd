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
@onready var sprite: TextureRect = $MarginContainer/Sprite
@onready var threat_info
@onready var tooltip: PanelContainer = $Tooltip
@onready var threat_name: Label = $Tooltip/MarginContainer/VBoxContainer/Name
@onready var description: RichTextLabel = $Tooltip/MarginContainer/VBoxContainer/Description

func _ready() -> void:
	threat_info = ui.get_new_threat()
	if threat_info:
		sprite.texture = threat_info.texture
		threat_name.text = threat_info.name
		description.text = threat_info.description
		tooltip.visible = false
	else:
		self.queue_free()


func _process(delta: float) -> void:
	if not disappearing:
		current_size += (target_size - current_size)/30 * delta * 120
	else:
		current_size += (current_size - (target_size + 0.1))/30 * delta * 120
		if current_size <= 0.0:
			self.queue_free()
	custom_minimum_size = 150 * Vector2.ONE * current_size
	for constant in margin_cont_consts:
		margin_container.add_theme_constant_override(constant, int(current_size * 20.0))
	custom_maximum_size = custom_minimum_size
	button_pressed = (ui.selected_threat == threat_info.idx)
	
	if disappearing:
		return
	
	if hover == true:
		target_size = 1.2
	else:
		if ui.selected_threat != threat_info.idx:
			target_size = 1.0
		else:
			target_size = 1.2

func _on_mouse_entered() -> void:
	hover = true
	tooltip.visible = true

func _on_mouse_exited() -> void:
	hover = false
	tooltip.visible = false

func _on_button_down() -> void:
	ui.selected_threat = threat_info.idx
