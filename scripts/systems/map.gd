class_name Map extends Control

const ANIM_OPEN: StringName = "open_map"
const ANIM_CLOSE: StringName = "close_map"

## The y position range for grabbing and dragging the computer sprite 
@export var _dragging_range: Vector2
@export var _is_closed_on_ready: bool = true
@export var _closing_speed_rate: float = 1
@export_category('Components')
@export var _drag_hitbox: Control
@export var _anim_player: AnimationPlayer
@export var _tabs_manager: TabsManager
@export var _super_computer_parent: Control
@export var _super_computer_sprite: AnimatedSprite2D
@export var _screen_bounds: Control
@export_category('Computer Buttons')
@export var _button_computer_left: ShipButton
@export var _button_computer_right: ShipButton
@export var _button_computer_select: ShipButton

var _is_open: bool
var _previous_puter_move_speed: float
var _previous_mouse_poisition: Vector2
var _previous_puter_position: Vector2
var _is_mouse_over_grab: bool
var _is_dragging: bool

var selected_indicator_index: int = -1
var revealed_indicators: Array[StarIndicator]

var ctxt: Context
var initialized: bool = false
func initialize(context: Context = null):
	self.ctxt = context
	_super_computer_sprite.play('default')
	
	_button_computer_left.toggle_disabled(true)
	_button_computer_right.toggle_disabled(true)
	_button_computer_select.toggle_disabled(true)
	
	Events.energy_dashboard.launched.connect(play_close)
	_drag_hitbox.mouse_entered.connect(func(): _is_mouse_over_grab = true)
	_drag_hitbox.mouse_exited.connect(func(): _is_mouse_over_grab = false)
	
	Events.map.tab_changed.connect(func(tab: Tab, prev_tab: Tab):
		if not tab: ctxt.global_info.clear_destination()
	)
	
	if _is_closed_on_ready: play_close()
	initialized = true

func _process(_delta):
	if not initialized: return
	_update_computer_dragging(_delta)
	
	var speed: float = (_previous_puter_position - _super_computer_parent.position).length() / _delta
	Events.map.moving_puter.emit(speed, _previous_puter_move_speed)
	_previous_puter_move_speed = speed
	_previous_puter_position = _super_computer_parent.position
	_previous_mouse_poisition = get_global_mouse_position()

func _update_computer_dragging(delta: float)-> void:
	if _is_dragging:
		if Input.is_action_just_released("tap"):
			_is_dragging = false
			Events.map.handle_let_go.emit()
		else:
			var offset: float = get_global_mouse_position().y - _previous_mouse_poisition.y
			_super_computer_parent.position.y = clamp(
				_super_computer_parent.position.y + offset, 
				_dragging_range.x, _dragging_range.y)
	else:
		if _is_mouse_over_grab and Input.is_action_just_pressed("tap"):
			_is_dragging = true
			Events.map.handle_grab.emit()

func play_open(force: bool = false):
	if force or (not _is_open and not _anim_player.is_playing()):
		if _anim_player.is_playing(): await _anim_player.animation_finished
		_anim_player.play(ANIM_OPEN)
		_tabs_manager.current_active_tab.show()
func play_close():
	var t: float 
	var prev_frame_time: float = ctxt.funky.get_ticks_sec()
	var initial_y: float = _super_computer_parent.position.y
	while t <= 1:
		var delta: float = ctxt.funky.get_ticks_sec() - prev_frame_time
		prev_frame_time = ctxt.funky.get_ticks_sec()
		t += delta * _closing_speed_rate
		_super_computer_parent.position.y = clampf(
			lerpf(initial_y, _dragging_range.x, t), _dragging_range.x, _dragging_range.y) 
		await get_tree().process_frame
 
func open():
	_is_open = true
	Events.map.opened.emit(_is_open)
func close():
	_is_open = false
	Events.map.opened.emit(_is_open)

func get_indicator_normalized_position(indicator: StarIndicator)-> Vector2:
	return Vector2(
		remap(indicator.global_position.x - _screen_bounds.global_position.x,
			 0, _screen_bounds.size.x, 0, 1),
		remap(indicator.global_position.y - _screen_bounds.global_position.y,
			0, _screen_bounds.size.y, 0, 1)
	)

func get_normalized_stars_positions()-> Array[Vector2]:
	var positions: Array[Vector2]
	for indicator: StarIndicator in revealed_indicators:
		var pos: Vector2 = get_indicator_normalized_position(indicator)
		positions.append(pos)
	return positions
