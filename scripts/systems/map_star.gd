class_name MapStar extends Control

const ANIM_OPEN_PROPERTIES = 'MapStar/open_properties'

@export var _anim_player: AnimationPlayer
@export var _texture_rect: TextureRect
@export var _label_name: Label
@export var _label_info: Label
@export var _label_luminosity: Label
@export var _label_signal_echo: Label
@export var _label_time_dialation: Label
@export var _star_display_parent: Node2D

signal _star_changed
var star: Star:
	set(v):
		star = v
		if v: Events.map.selected_star.emit(v)
		_star_changed.emit()

func _ready():
	_set_star_texture()
	_star_changed.connect(_set_star_texture)
	Events.energy_dashboard.launch_ended_star.connect(_on_star_reached)
	_toggle_properties_visbility(false)
	visibility_changed.connect(func(): _toggle_properties_visbility(visible))

func _set_star_texture()-> void:
	if not star: 
		_label_info.text = "NO STAR\nSELECTED"
		_label_luminosity.text = "-"
		_label_signal_echo.text = "-"
		_label_time_dialation.text = "-"
	else:
		print("TODO: Dont show name unless explored")
		_label_name.text = star.name
		_label_info.text = "" 
		_texture_rect.texture = star.texture_medium_variant
		_label_luminosity.text = str(star.luminosity)
		_label_signal_echo.text = str(star.signal_echo)
		_label_time_dialation.text = str(star.time_modulation)

func _toggle_properties_visbility(toggle_on: bool)-> void:
	if _anim_player.is_playing(): await _anim_player.animation_finished
	if toggle_on: _anim_player.play(ANIM_OPEN_PROPERTIES)
	else: _anim_player.play(ANIM_OPEN_PROPERTIES, -1.0, -1.0, true)

func _on_star_reached()-> void:
	GlobalInfo.star = star
	star = null

func _on_star_load()-> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = star.texture_large_variant
	for child: Node in _star_display_parent.get_children(): child.queue_free()
	_star_display_parent.add_child(sprite)
