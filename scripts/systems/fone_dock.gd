class_name FoneDock extends Control

@export var _label: Label
@export var _max_numbers_length: int = 3
@export var _keypad_grid: GridContainer
@export var fone: Fone
@export var _light: Light
@export var _animator: AnimationPlayer

signal in_call_changed(in_call: bool)
var in_call: bool:
	set(v):
		if v != in_call: 
			in_call = v
			print(in_call)
			in_call_changed.emit(v)
var _keys: Array[KeypadButton]

signal state_changed
var state: State = State.NULL:
	set(v):
		if state != v:
			state = v
			state_changed.emit()
		#print('DOCK: ', str(State.find_key(state)))
enum State{
	NULL, DISABLED, READY, CALLING, RINGING, LISTENING
}

signal star_changed
var star: Star:
	set(v):
		star = v
		star_changed.emit()

func _ready():
	for child: KeypadButton in _keypad_grid.get_children(): 
		_keys.append(child)
		child.key_pressed.connect(_on_key_pressed)
	
	_label.text = ''
	star_changed.connect(_on_star_changed)
	fone.state_changed.connect(_on_fone_state_changed)
	state_changed.connect(_on_state_changed)
	
	state = State.DISABLED
	_update_visibility()


func _on_key_pressed(key: KeypadButton)-> void:
	if not(state == State.READY or state == State.DISABLED or state == State.LISTENING):
		return
	if key.value >= 0:
		_label.text += str(key.value)
		if _label.text.length() > _max_numbers_length:
			_label.text = _label.text.trim_prefix(_label.text[0])
	else:
		if key.value == -1: _label.text = ''
		elif key.value == -2: 
			if state not in [State.READY, State.LISTENING]:
				_label.text = ''
			else:
				_call_number(_label.text)

func _call_number(number: String)-> void:
	if number.length() != _max_numbers_length:
		push_error('Calling number exceeds maximum length')
		return
	if in_call: 
		print('already in call')
		return
	state = State.CALLING
	match number:
		'000':
			if fone.state != Fone.State.DOCKED:
				state = State.LISTENING
		_:
			print('TODO: logic for stations numbers')
	
	in_call = true
	
	if not star.is_signal_echo_scanned:
		ctxt.global_info.energy_count -= ctxt.global_info.COST.SCAN_ECHO
	star.is_signal_echo_scanned = true
	Events.landline.called_number.emit(int(number))

func _on_echo_emit()-> void:
	pass

func _on_echo_hit()-> void:
	pass

func _on_echo_received()-> void:
	if fone.state == Fone.State.DOCKED:
		state = State.RINGING
	pass

func _on_fone_state_changed()-> void:
	match fone.state:
		Fone.State.DOCKED:
			_label.text = ''
			if state == State.LISTENING:
				state = State.READY if star else State.DISABLED
				in_call = false
		_:
			state = State.LISTENING

func _on_star_changed()-> void:
	if star:
		state = State.READY
		state_changed.emit()
	else:
		state = State.DISABLED
	in_call = false
	_update_visibility()

var is_hidden: bool
func _update_visibility()-> void:
	if star and is_hidden: 
		is_hidden = false
		_animator.play_backwards('hide')
	elif not is_hidden: 
		_animator.play('hide')
		is_hidden = true

func _on_state_changed()-> void:
	match state:
		State.DISABLED:
			_light.set_brightness(0)
		_:
			if star: 
				if star.is_signal_echo_scanned:
					_light.set_brightness(1)
				else:
					_light.blink()
			else:
				_light.set_brightness(0)
	if state == State.RINGING:
		fone.animator.play("ring")
	else:
		fone.animator.play('RESET')

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
