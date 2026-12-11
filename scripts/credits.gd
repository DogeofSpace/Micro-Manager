extends Control

@onready var credits_animation: AnimationPlayer = $CreditsAnimation
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var game: Node2D = $/root/Game
@onready var credits_container: VBoxContainer = $CreditsContainer

var fade_stage := 1
func _on_button_pressed() -> void:
	credits_animation.play("Fade to Black")



func _on_credits_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name != "Fade to Black":
		return
	if fade_stage == 1:
		game.reset()
		credits_container.visible = false
		fade_stage = 2
		credits_animation.play_backwards("Fade to Black")
		ui.open_menu("Main Menu")
	else:
		self.queue_free()
