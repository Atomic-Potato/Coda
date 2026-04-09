class_name TabCable extends Control

@export var tab: Tab
@export var _hitbox: Control
@export var _rope_renderer: RopeRenderer
@export var _docked_texture: CompressedTexture2D
@export var _released_texture: CompressedTexture2D
@export var light: Light
var tabs_manager: TabsManager

var _is_tab_active

var _state: State = State.RELEASED
enum State{
	DOCKED,
	JUST_GRABED,
	JUST_RELEASED,
	GRABBED,
	RELEASED,
}

var ctxt: Context
var initialized: bool
func initialize(context: Context = null):
	self.ctxt = context
	light.set_brightness(0)
	initialized = true
	
func _process(_delta):
	if not initialized: return
	_select_state()
	_update_state()

func _select_state():
	if (_state == State.DOCKED and _is_tab_active) or _state == State.RELEASED:
		if ctxt.funky.is_mouse_over(_hitbox) and Input.is_action_just_pressed("tap"):
			_state = State.JUST_GRABED
	else:
		if _state == State.JUST_GRABED and Input.is_action_pressed("tap"):
			_state = State.GRABBED
		elif _state == State.GRABBED:
			if Input.is_action_just_released("tap"):
				if ctxt.funky.is_mouse_over(tabs_manager.cable_input_hitbox):
					_state = State.DOCKED
				else:
					_state = State.JUST_RELEASED
			elif Input.is_action_pressed("tap"):
					_state = State.GRABBED
		else:
			_state = State.RELEASED

func _update_state():
	match _state:
		State.DOCKED:
			## NOTE: use this statement for logic at the start of the state
			if Input.is_action_just_released("tap"):
				_activate_tab()
			
			# positioning
			_rope_renderer.end_point_texture_rotator_parent.global_position = \
				tabs_manager.input_docking_position.global_position
			# fixing rope
			_rope_renderer.has_endpoint = true
			_rope_renderer.end_point_texture.texture = _docked_texture
			#_rope_renderer.end_point_texture_rotator.rotation_degrees = 0
			
		State.JUST_GRABED:
			if _is_tab_active:
				unplug_cable()
				tabs_manager.switch_to_tab(null, null)
			_rope_renderer.has_endpoint = true
			_rope_renderer.end_point_texture.texture = _released_texture
			Events.map.cable_grab.emit()
			
		State.JUST_RELEASED:
			_state_update_just_released()
			Events.map.cable_drop.emit()
		
		State.RELEASED:
			if pow(_rope_renderer.get_rope_max_length(), 2) \
				>= _rope_renderer.start_point.global_position.distance_squared_to(
					_rope_renderer.end_point.global_position):
				_rope_renderer.extra_node_distance -= 1
				Events.map.cable_drag_in.emit()
		
		State.GRABBED:
			var is_over_input: bool =  ctxt.funky.is_mouse_over(tabs_manager.cable_input_hitbox)
			
			# rotation and position
			_rope_renderer.end_point.global_position = get_global_mouse_position()
			_rope_renderer.end_point_texture_rotator.rotation_degrees = 0 \
				if not is_over_input else 90
			
			# texture
			var texture: CompressedTexture2D = \
				_docked_texture if is_over_input else _released_texture
			if _rope_renderer.end_point_texture.texture != texture: 
				_rope_renderer.end_point_texture.texture = texture
			
			# expanding the rope
			if pow(_rope_renderer.get_rope_max_length(), 2) \
				< _rope_renderer.start_point.global_position.distance_squared_to(
					get_global_mouse_position()):
				_rope_renderer.extra_node_distance += 1
				Events.map.cable_drag_out.emit()

func _activate_tab()-> void:
	tabs_manager.switch_to_tab(tab, self)
	_is_tab_active = true
	light.set_brightness(1)

func unplug_cable()-> void:
	_is_tab_active = false
	_state_update_just_released()
	light.set_brightness(0)

func _state_update_just_released()-> void:
	_rope_renderer.has_endpoint = false
	_rope_renderer.end_point_texture.texture = _released_texture
	
