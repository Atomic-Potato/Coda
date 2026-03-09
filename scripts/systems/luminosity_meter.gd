class_name LuminosityMeter extends Node

@export var _small_light: Light
@export var _big_light: Light
@export var _button: ShipButton
@export_category("Brightness Levels")
@export_range(0, 1) var _none_birghtness: float = 0.1
@export_range(0, 1) var _low_birghtness: float = .25
@export_range(0, 1) var _mid_birghtness: float = .6
@export_range(0, 1) var _high_birghtness: float = 1

signal state_changed
var state: State:
	set(v):
		if state != v:
			state = v
			state_changed.emit()
enum State{
	DISABLED, READY, SCANNED
}

signal star_changed
var star: Star:
	set(v):
		star = v
		if not v: _button.toggle_disabled(false)
		star_changed.emit()

var _is_panicing: bool

func _ready():
	_hide_lights()
	star_changed.connect(_on_star_changed)
	_button.button_down.connect(_on_button)
	Events.panic.connect(_panic)

func _on_star_changed()-> void:
	if not star:
		state = State.DISABLED 
		_hide_lights()
	else:
		_adjust_lights()

func _hide_lights()-> void:
	_small_light.set_brightness(0)
	_big_light.set_brightness(0)

func _on_button()-> void:
	if not (star and not star.is_luminosity_scanned and not _is_panicing): return
	star.is_luminosity_scanned = true
	GlobalInfo.energy_count -= GlobalInfo.COST.SCAN_LUMIN
	_adjust_lights()

func _adjust_lights()-> void:
	if not star: return
	if not star.is_explored:
		if star.is_luminosity_scanned:
			state = State.SCANNED
			_small_light.set_brightness(1)
			_adjust_big_light_brightness(2.25)
			_button.toggle_disabled(true)
		else: 
			state = State.READY
			_small_light.blink()
			_big_light.set_brightness(0)
			_button.toggle_disabled(false)
	else:
		state = State.SCANNED
		_small_light.set_brightness(1)
		_adjust_big_light_brightness()
		_button.toggle_disabled(true)

func _adjust_big_light_brightness(time: float = .25)-> void:
	match star.lumin:
		Star.Luminosity.NONE: _big_light.set_brightness(_none_birghtness, true, time)
		Star.Luminosity.LOW: _big_light.set_brightness(_low_birghtness, true, time)
		Star.Luminosity.MEDIUM: _big_light.set_brightness(_mid_birghtness, true, time)
		Star.Luminosity.HIGH: _big_light.set_brightness(_high_birghtness, true, time)

func _panic(toggled_on: bool)-> void:
	_is_panicing = toggled_on
	if not toggled_on:
		star = star
