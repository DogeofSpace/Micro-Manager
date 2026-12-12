extends Control

@onready var ui: Control = $".."
@onready var menu_animation: AnimationPlayer = $"Start Menu Animation"
@onready var game: Node2D = $/root/Game
@onready var sfx_menu_button: AudioStreamPlayer = $"Sfx Menu Button"


var will_delete := false

func _on_back_button_pressed() -> void:
	sfx_menu_button.play()
	close_this_menu()
	ui.open_menu("Main Menu")

func close_this_menu():
	menu_animation.play_backwards("Start Menu")
	will_delete = true


func _on_start_menu_animation_animation_finished(_anim_name: StringName) -> void:
	if will_delete:
		self.queue_free()


func _on_tut_button_pressed() -> void:
	sfx_menu_button.play()
	close_this_menu()
	game.start_game(true)


func _on_no_tut_button_pressed() -> void:
	sfx_menu_button.play()
	close_this_menu()
	game.start_game(false)
