class_name LuminosityMeter extends Node

@export var _small_light: Light
@export var _big_light: Light
@export var _button: ShipButton
@export var _animator: AnimationPlayer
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
	NULL, DISABLED, READY, SCANNED
}

signal star_changed
var star: Star:
	set(v):
		star = v
		if not v: _button.toggle_disabled(false)
		star_changed.emit()

var _is_panicing: bool

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
	_on_star_changed()
	star_changed.connect(_on_star_changed)
	star_changed.connect(_select_state)
	_button.button_down.connect(_on_button)
	state_changed.connect(_update_state_logic)
	Events.panic.connect(_panic)
	_select_state()
	
func _select_state()-> void:
	if not star:
		state = State.DISABLED
	else:
		if star.is_luminosity_scanned:
			state = State.SCANNED
		else:
			state = State.READY

func _update_state_logic()-> void:
	match state:
		State.DISABLED:
			_small_light.set_brightness(0)
			_big_light.set_brightness(0)
			_button.toggle_disabled(false)
			_button.is_high = false
	
		State.READY:
			_small_light.blink()
			_big_light.set_brightness(0)
			_button.toggle_disabled(false)
			_button.is_high = true
		
		State.SCANNED:
			_small_light.set_brightness(1)
			_adjust_big_light_brightness(2.25)
			_button.toggle_disabled(true)

func _on_button()-> void:
	if not (star and not star.is_luminosity_scanned): return
	star.is_luminosity_scanned = true
	ctxt.global_info.energy_count -= ctxt.global_info.COST.SCAN_LUMIN
	_select_state()

func _adjust_big_light_brightness(time: float = .25)-> void:
	match star.lumin:
		Star.Luminosity.NONE: _big_light.set_brightness(_none_birghtness, true, time)
		Star.Luminosity.LOW: _big_light.set_brightness(_low_birghtness, true, time)
		Star.Luminosity.MEDIUM: _big_light.set_brightness(_mid_birghtness, true, time)
		Star.Luminosity.HIGH: _big_light.set_brightness(_high_birghtness, true, time)

var is_hidden: bool
func _on_star_changed()-> void:
	if star and is_hidden: 
		is_hidden = false
		_animator.play_backwards('hide')
	elif not is_hidden: 
		_animator.play('hide')
		is_hidden = true

func _panic(toggled_on: bool)-> void:
	_is_panicing = toggled_on
	if not toggled_on:
		star = star
