class_name MapStar extends Control

const ANIM_OPEN_PROPERTIES = 'MapStar/open_properties'

@export var _anim_player: AnimationPlayer
@export var _texture_rect: TextureRect
@export var _label_name: Label
@export var _label_info: Label
@export var _label_luminosity: Label
@export var _label_signal_echo: Label
@export var _label_time_dialation: Label
@export var _button_select: Button
@export_category('Devices')
@export var lumin_meter: LuminosityMeter

signal _star_changed
var star: Star:
	set(v):
		star = v
		lumin_meter.star = v
		_star_changed.emit()
		_set_star_texture()
		_update_select_visibility()

func _ready():
	# Initialization
	_update_select_visibility()
	
	# Events
	Events.energy_dashboard.launch_ended.connect(_on_star_reached)
	visibility_changed.connect(func(): _toggle_properties_visbility(visible))
	_button_select.button_down.connect(_set_destination)
	Events.global_info.destination_star_changed.connect(_update_select_visibility)

func _set_star_texture()-> void:
	if not star: 
		_label_name.text = "#####"
		_label_info.text = "NO STAR\nSELECTED"
		_texture_rect.texture = null
		_label_luminosity.text = "-"
		_label_signal_echo.text = "-"
		_label_time_dialation.text = "-"
	else:
		if star.is_explored: _label_name.text = star.name
		_label_info.text = "" 
		_texture_rect.texture = star.texture_medium_variant
		_label_luminosity.text = str(star.luminosity)
		_label_signal_echo.text = str(star.signal_echo)
		_label_time_dialation.text = str(star.time_modulation)

func _toggle_properties_visbility(toggle_on: bool)-> void:
	if _anim_player.is_playing(): await _anim_player.animation_finished
	if toggle_on: _anim_player.play(ANIM_OPEN_PROPERTIES)
	else: _anim_player.play(ANIM_OPEN_PROPERTIES, -1.0, -1.0, true)

func _update_select_visibility()-> void:
	if GlobalInfo.star == star or GlobalInfo.destination_star == star or star == null:
		_button_select.hide()
	else: _button_select.show()

func _set_destination()-> void:
	if star: GlobalInfo.destination_star = star

func _on_star_reached()-> void:
	# Set new star
	if GlobalInfo.destination_star:
		GlobalInfo.star = GlobalInfo.destination_star
		GlobalInfo.star.is_explored = true
		GlobalInfo.clear_destination()
	# Clear map
	star = null
	_set_star_texture()
	_update_select_visibility()
