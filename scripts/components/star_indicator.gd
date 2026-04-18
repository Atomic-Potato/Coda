class_name StarIndicator extends Control

@export var _button: Button
var star: Star:
	set(v):
		star = v
		_load_star_sequence_to_scene()

signal selected_star(star: Star, indicator: StarIndicator)

var ctxt: Context
func initialize(context: Context = null):
	_button.pressed.connect(func(): selected_star.emit(star, self))
	self.ctxt = context

func _load_star_sequence_to_scene()->void:
	if not star: return
	star.entry_sequence = ctxt.game_man.instantiate(star.entry_sequence_scene)
	add_child(star.entry_sequence)
