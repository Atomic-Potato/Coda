class_name LuminosityMeter extends Node

@export var _small_light: Light
@export var _big_light: Light
@export var _button: Button

signal star_changed
var star: Star:
	set(v):
		star = v
		star_changed.emit()

func _ready():
	Events.map.opened.connect(func (is_opened:bool): if not is_opened: star = null)
	star_changed.connect(_on_star_changed)

func _on_star_changed()-> void:
	if not star:
		_small_light.hide()
		_big_light.hide()
	else:
		if not star.is_explored:
			_small_light.show()
			_small_light.blink()
