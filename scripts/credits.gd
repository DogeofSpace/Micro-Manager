extends Control

@onready var credits_animation: AnimationPlayer = $CreditsAnimation
@onready var ui: Control = $/root/Game/UICanvas/UI
@onready var game: Node2D = $/root/Game
@onready var credits_container: VBoxContainer = $CreditsContainer
@onready var sfx_click: AudioStreamPlayer = $"Sfx Click"
@onready var credits_music: AudioStreamPlayer = $"Credits Music"

var fade_stage := 1
var time_elapsed := 0.0
var fade_out := false

func _ready() -> void:
	sfx_click.play()
	credits_music.volume_linear = 0
	credits_music.play()

func _process(delta: float) -> void:
	time_elapsed += delta
	if not fade_out:
		credits_music.volume_linear = min(1, time_elapsed / 10) / 2.0
	else:
		credits_music.volume_linear = max(0, 1 - time_elapsed)/2

func _on_button_pressed() -> void:
	credits_animation.play("Fade to Black")
	fade_out = true
	time_elapsed = 0.0

func _on_credits_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name != "Fade to Black":
		return
	if fade_stage == 1:
		game.reset()
		credits_container.visible = false
		fade_stage = 2
		credits_animation.play_backwards("Fade to Black")
		ui.open_menu("Main Menu")
		credits_music.stop()
	else:
		self.queue_free()
