extends Control

@onready var light_overlay: ColorRect = $LightOverlay
@onready var dark_overlay: ColorRect = $DarkOverlay
@onready var death_ui: MarginContainer = $DeathUI
@onready var ui_fade: AnimationPlayer = $UIFade
@onready var win_ui: MarginContainer = $WinUI
@onready var continue_button: Button = $WinUI/VBoxContainer/ContinueButton
@onready var game: Node2D = $/root/Game
@onready var threat_selection: HBoxContainer = $WinUI/VBoxContainer/ThreatSelection
@onready var win_message: Label = $WinUI/VBoxContainer/WinMessage
@onready var amber: Node2D = $/root/Game/UICanvas/UI/AMBER
@onready var music: AudioStreamPlayer = $"../../Music"
@onready var player: CharacterBody2D = $"../../Player"
@onready var glitch_message: Sprite2D = $"CenterContainer/Glitch Message/Glitch Message"
@onready var glitch_message_timer: Timer = $"CenterContainer/Glitch Message/Glitch Message Timer"
@onready var noise_overlay: TextureRect = $NoiseOverlay
@onready var menu_music: AudioStreamPlayer = $"../../Menu Music"

@onready var sfx_menu_button: AudioStreamPlayer = $"Sfx Menu Button"
@onready var sfx_warning: AudioStreamPlayer = $"Sfx Warning"
@onready var sfx_safe: AudioStreamPlayer = $"Sfx Safe"
@onready var sfx_wind: AudioStreamPlayer = $"Sfx Wind"
@onready var fade_to_black: ColorRect = $FadeToBlack

var menus := {
	"Main Menu" : preload("res://scenes/main_menu.tscn"),
	"Start Menu" : preload("res://scenes/start_menu.tscn")
}


var overlay_alp := 0.0
var overlay = false
var available_threats := range(1, 7)
var selected_threat := -1
var glitch_message_show := false
var target_noise_alp := 0.0

func _ready() -> void:
	noise_overlay.modulate.a = 0
	death_ui.visible = false

func _process(delta: float) -> void:
	noise_overlay.texture.noise.seed += 1
	noise_overlay.modulate.a += (target_noise_alp / 3 - noise_overlay.modulate.a)/50 * delta * 120
	overlay_alp += (int(overlay)/3.0 - overlay_alp)/50 * delta * 120
	dark_overlay.color.a = overlay_alp
	light_overlay.color.a *= 0.99
	if overlay:
		dark_overlay.visible = true
	else:
		dark_overlay.visible = false
	
	if selected_threat > -1:
		continue_button.disabled = false
	
	if glitch_message.visible:
		glitch_message.position = Vector2(randf_range(-5,5), randf_range(-5,5))
		glitch_message.rotation_degrees = randf_range(-2,2)
	
	if glitch_message_show:
		glitch_message.visible = true
		glitch_message.scale += (Vector2.ONE * 0.8 - glitch_message.scale) / 15 * delta * 120
	elif glitch_message.visible:
		glitch_message.scale += (glitch_message.scale - Vector2.ONE * 0.8 * 1.05) / 15 * delta * 120
		if glitch_message.scale.x <= 0:
			glitch_message.scale = Vector2()
			glitch_message.visible = false
	
	if player.is_on_floor() and sfx_wind.playing:
		sfx_wind.stop()
		player.sfx_slide_kick.play()



func _on_restart_button_button_down() -> void:
	sfx_menu_button.play()
	amber.enable()
	if game.current_level:
		game.current_level = 1
	death_ui.visible = false
	overlay = false
	player.y_frozen = false
	player.visible = true
	player.control = true
	player.state = "Slide Kick"
	game.current_threats = [0]
	available_threats = range(1, 7)
	game.load_level()
	player.velocity.y = 1000
	sfx_wind.play()

func show_death_screen():
	ui_fade.play("Death")
	ui_fade.seek(0)
	death_ui.visible = true
	overlay = true
	amber.disable()
	music.stop()

func show_win_screen():
	sfx_safe.play()
	sfx_wind.play()
	ui_fade.play("Win")
	ui_fade.seek(0)
	var buttons : int
	if game.current_level == 0:
		win_message.text = "ARE YOU READY?"
		buttons = 1
	elif game.current_level == 5:
		win_message.text = "THE END?"
		buttons = 1
	else:
		win_message.text = "PICK YOUR POISON"
		buttons = 3
	overlay = true
	amber.disable()
	for x in range(buttons):
		var threat_button = preload("res://scenes/threat_select.tscn").instantiate()
		threat_selection.add_child(threat_button)


func _on_continue_button_button_down() -> void:
	sfx_menu_button.play()
	game.current_level += 1
	game.current_threats.append(selected_threat)
	if selected_threat == 7:
		game.current_threats = []
	game.load_level()
	ui_fade.play_backwards("Win")
	overlay = false
	continue_button.disabled = true
	for child in threat_selection.get_children():
		if not child.threat_info.idx == selected_threat:
			available_threats.append(child.threat_info.idx)
		child.disappearing = true
	selected_threat = -1
	amber.enable()

func get_new_threat():
	var button_threat : int
	if available_threats:
		button_threat = available_threats.pick_random()
	else:
		return
	if game.current_level == 0:
		button_threat = 0
	elif game.current_level == 5:
		button_threat = 7
	if available_threats.has(button_threat):
		available_threats.erase(button_threat)
	return load("res://resources/Threat " + str(button_threat) +".tres")

func flash():
	light_overlay.color.a = 1.0

func open_menu(menu_name : String):
	add_child(menus.get(menu_name).instantiate())
	if not menu_music.playing:
		menu_music.play()

func credits():
	add_child(preload("res://scenes/credits.tscn").instantiate())

func level_started():
	glitch_message.scale = Vector2()
	glitch_message_show = true
	glitch_message_timer.start()
	sfx_warning.play()

func _on_glitch_message_timer_timeout() -> void:
	glitch_message_show = false

func set_noise_fade(value : float):
	target_noise_alp = value


func _on_exit_button_button_down() -> void:
	ui_fade.play("Quick Fade")

func _on_ui_fade_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Quick Fade" and death_ui.visible:
		death_ui.visible = false
		ui_fade.play_backwards("Quick Fade")
		overlay = false
		open_menu("Main Menu")
		game.deload_level()
		game.reset()
		available_threats = range(1, 7)
