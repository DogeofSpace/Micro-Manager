extends Node

@onready var threats := get_parent()
@onready var game: Node2D = $/root/Game
var time_til_threat := 999.9
var current_activable_threats := []
var most_recent_threat := 0
const threat_names := [
	"Mines",
	"Patience",
	"Remember",
	"Heat Sink",
	"Keypad",
	"Warning"
]
const non_activable_threats := [
	0,
	4
]


func _process(delta: float) -> void:
	if not threats.get_meta("Enabled"):
		return
	
	if time_til_threat > 0:
		time_til_threat -= delta
	elif current_activable_threats:
		var threat_to_activate = current_activable_threats.pick_random()
		while threat_to_activate == most_recent_threat and current_activable_threats.size() > 1:
			threat_to_activate = current_activable_threats.pick_random()
		most_recent_threat = threat_to_activate
		threats.find_child(threat_names[threat_to_activate - 1], true, false).activate()
		time_til_threat = randf_range(10, 20) / pow(current_activable_threats.size(), 1.2)

func start_threat_arrival():
	time_til_threat = 3.0
	current_activable_threats = []
	for threat in game.current_threats:
		if non_activable_threats.has(threat):
			continue
		current_activable_threats.append(threat)
