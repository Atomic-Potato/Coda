class_name TimeScope extends Control

@export var frequency_range: Vector2 = Vector2(0, PI)
@export var amplitude_range: Vector2 = Vector2(0,9)
@export_category('Components')
@export var _sine_wave: FunctionDrawer
@export var _frequency_handle: HSlider
@export var _amplitude_handle: VSlider
@export var _wave_animator: AnimationPlayer
@export var _accuracy_label: Label
@export var _accuracy_light: Light
@export var _state_light: Light
@export var _switch: ShipButton
@export var _animator: AnimationPlayer

signal accuracy_found

signal state_changed(prev_state: State)
var state: State = State.NULL:
	set(v):
		if state != v:
			var prev: State = state
			state = v
			if prev != v:
				state_changed.emit(prev)
enum State{
	NULL, DISABLED, READY, ACTIVE, USED
}

signal star_changed
var star: Star:
	set(v):
		star = v
		star_changed.emit()

var ctxt: Context
var initialized: bool
func initialize(context: Context = null):
	self.ctxt = context
	
	_update_visibility()
	
	state_changed.connect(_on_state_changed)
	state = State.DISABLED
	
	_frequency_handle.value_changed.connect(_on_frequency_update)
	_amplitude_handle.value_changed.connect(_on_amplitude_update)
	_on_frequency_update(_frequency_handle.value)
	_on_amplitude_update(_amplitude_handle.value)
	
	_switch.button.pressed.connect(_on_switch_pressed)
	star_changed.connect(_on_star_update)
	
	initialized = true

func _process(_delta):
	if not initialized: return
	_select_state()

func _select_state()-> void:
	if not star:
		state = State.DISABLED
	else:
		if _switch.button.button_pressed:
			state = State.ACTIVE
		else:
			if star.is_energy_scanned:
				state = State.USED
			else:
				state = State.READY

func _on_state_changed(prev_state: State)-> void:
	match state:
		State.DISABLED:
			_state_light.set_brightness(0)
			_accuracy_light.set_brightness(0, false)
			_accuracy_label.hide()
			_switch.button.button_pressed = false
			if prev_state == State.ACTIVE:
				_wave_animator.play('flicker_on', -1, -3)
			
		State.READY, State.USED:
			if star.is_energy_scanned: _state_light.set_brightness(1)
			else: _state_light.blink()
			if prev_state == State.ACTIVE:
				_wave_animator.play('flicker_on', -1, -3, true)
			_switch.button.button_pressed = false
			_accuracy_label.hide()
			_accuracy_light.set_brightness(0, false)
		
		State.ACTIVE:
			_state_light.set_brightness(1)
			_accuracy_label.show()
			_wave_animator.play('flicker_on', -1, 3)
			_update_accuracy()
			if not star.is_energy_scanned:
				star.is_energy_scanned = true
				ctxt.global_info.energy_count -= ctxt.global_info.COST.SCAN_TIME

func _on_star_update()-> void:
	# This is an exception
	state = State.DISABLED
	_update_visibility()

var is_hidden: bool
func _update_visibility()-> void:
	if star and is_hidden: 
		is_hidden = false
		_animator.play_backwards('hide')
	elif not is_hidden: 
		_animator.play('hide')
		is_hidden = true

func _on_frequency_update(value: float)-> void:
	_sine_wave.frequency = remap(value,
		_frequency_handle.min_value, _frequency_handle.max_value,
		frequency_range.x, frequency_range.y)
	_update_accuracy()
	Events.time_scope.tick_dragged.emit(value, _frequency_handle.min_value, _frequency_handle.max_value)

func _on_amplitude_update(value: float)-> void:
	_sine_wave.amplitude = remap(value,
		_amplitude_handle.min_value, _amplitude_handle.max_value,
		amplitude_range.x, amplitude_range.y)
	_update_accuracy()
	Events.time_scope.tick_dragged.emit(value, _amplitude_handle.min_value, _amplitude_handle.max_value)

func _update_accuracy()-> void:
	if state != State.ACTIVE: return
	
	var amplitude_distance: float = ctxt.funky.get_distance_from_target(
		remap(_amplitude_handle.value, _amplitude_handle.min_value, _amplitude_handle.max_value, 0, 100), 
		star.amplitude, 0, 100
	)
	var frequency_distance: float = ctxt.funky.get_distance_from_target(
		remap(_frequency_handle.value, _frequency_handle.min_value, _frequency_handle.max_value, 0, 100),
		star.frequency, 0, 100
	)
	#print('amp ', int(amplitude_distance * 100), ' freq ', int(frequency_distance*100))
	var distance: int = remap(amplitude_distance + frequency_distance, 0,2, 0,1) * 100
	
	if distance >= 94:
		_accuracy_light.set_brightness(1, false)
		_accuracy_label.hide()
	else:
		_accuracy_light.set_brightness(0, false)
		_accuracy_label.show()
	_accuracy_label.text = str(distance)

func _on_switch_pressed()-> void:
	if not state == State.DISABLED: return
	await get_tree().create_timer(.5).timeout
	_switch.button.button_pressed = false
