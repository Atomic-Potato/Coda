class_name Handle extends Control

@export var _move_range: float = 12
@export var _hitbox: Control

signal pulled
var _is_pulled: bool
var _is_locked: bool

var _initial_position: Vector2i
var _max_position: Vector2i
var _is_grabbed: bool

var ctxt: Context
var initialized: bool = false
func initialize(context: Context = null):
	self.ctxt = context
	_initial_position = position
	_max_position = Vector2(position.x, position.y + _move_range)
	initialized = true

func _process(delta):
	if not initialized: return
	
	if _is_locked: return
	
	if ctxt.funky.is_mouse_over(_hitbox) and Input.is_action_just_pressed('tap'):
		_is_grabbed = true
	if _is_grabbed and Input.is_action_just_released("tap"):
		_is_grabbed = false
	
	if _is_grabbed:
		global_position.y = get_global_mouse_position().y
	else:
		if int(position.y) != _initial_position.y:
			position.y -= delta * 100
	position.y = clamp(position.y, _initial_position.y, _max_position.y)
	
	if not _is_pulled:
		if int(position.y) == _max_position.y:
			_is_pulled = true
			pulled.emit()
	else:
		if int(position.y) != _max_position.y:
			_is_pulled = false

func release():
	_is_locked = false
	_is_grabbed = false

func lock():
	_is_locked = true
	_is_grabbed = false
