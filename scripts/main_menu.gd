extends Control

@onready var ui: Control = $".."
@onready var menu_animation: AnimationPlayer = $"Main Menu Animation"
@onready var sfx_menu_button: AudioStreamPlayer = $"Sfx Menu Button"

var will_delete := false

func _on_start_button_pressed() -> void:
	sfx_menu_button.play()
	close_this_menu()
	ui.open_menu("Start Menu")


func _on_main_menu_animation_animation_finished(_anim_name: StringName) -> void:
	if will_delete:
		self.queue_free()

func close_this_menu():
	menu_animation.play_backwards("Main Menu")
	will_delete = true

func _on_exit_button_pressed() -> void:
	get_tree().quit()
