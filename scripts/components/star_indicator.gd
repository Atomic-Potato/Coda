class_name StarIndicator extends Control

@export var _button: Button
var star: Star:
	set(v):
		star = v
		_load_star_sequence_to_scene()

signal selected_star(star: Star, indicator: StarIndicator)

func _ready():
	_button.pressed.connect(func(): selected_star.emit(star, self))

func _load_star_sequence_to_scene()->void:
	if not star: return
	star.entry_sequence = star.entry_sequence_scene.instantiate()
	add_child(star.entry_sequence)
