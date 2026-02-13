class_name MapStar extends Control

const ANIM_OPEN_PROPERTIES = 'MapStar/open_properties'

@export var _anim_player: AnimationPlayer

func _ready():
	_toggle_properties_visbility(false)
	visibility_changed.connect(func(): _toggle_properties_visbility(visible))

func _toggle_properties_visbility(toggle_on: bool)-> void:
	if _anim_player.is_playing(): await _anim_player.animation_finished
	if toggle_on: _anim_player.play(ANIM_OPEN_PROPERTIES)
	else: _anim_player.play(ANIM_OPEN_PROPERTIES, -1.0, -1.0, true)
