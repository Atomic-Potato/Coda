class_name MapStar extends Tab

const ANIM_OPEN_PROPERTIES = 'MapStar/open_properties'

@export var _anim_player: AnimationPlayer
@export var _texture_rect: TextureRect
@export var _label_name: Label
@export var _label_info: Label
@export var _map: Map
@export var _star_animator: AnimationPlayer
@export_category('Devices')
@export var lumin_meter: LuminosityMeter
@export var _label_lumin_state: Label
@export var fone_dock: FoneDock
@export var _label_dial_state: Label
@export var time_scope: TimeScope
@export var _label_scope_state: Label

signal _star_changed
var star: Star:
	set(v):
		star = v
		if visible:
			lumin_meter.star = star
			fone_dock.star = star
			time_scope.star = star
		_set_star_texture()
		_star_changed.emit()

var indicators: Array[StarIndicator]

func _ready():
	# Initialization
	_update_select_visibility()
	
	# Events
	Events.energy_dashboard.launch_ended.connect(_on_star_reached)
	visibility_changed.connect(func(): _toggle_properties_visbility(visible))
	_button_computer_select.button_down.connect(_set_destination)
	Events.global_info.destination_star_changed.connect(_update_select_visibility)
	_button_computer_left.button_down.connect(_show_prev_star)
	_button_computer_right.button_down.connect(_show_next_star)
	
	# Devices signals
	lumin_meter.state_changed.connect(_on_lumin_state_changed)
	fone_dock.state_changed.connect(_on_dock_state_changed)
	time_scope.state_changed.connect(_on_scope_state_changed)
	
	fone_dock.in_call_changed.connect(_on_in_call_changed)
	
func on_show_tab()-> void:
	_update_arrows_visiblity()
	_update_select_visibility()
	_set_star_texture()
	lumin_meter.star = star
	fone_dock.star = star
	time_scope.star = star

func on_hide_tab()-> void:
	super.on_hide_tab()
	lumin_meter.star = null
	fone_dock.star = null
	time_scope.star = null

func _set_star_texture()-> void:
	if not star: 
		_label_name.text = "#####"
		_label_info.text = "NO STAR\nSELECTED"
		_texture_rect.texture = null
	else: 
		_label_name.text = star.name if star.is_explored else "???"
		_label_info.text = "" 
		_texture_rect.texture = star.texture_medium_variant

func _toggle_properties_visbility(toggle_on: bool)-> void:
	if _anim_player.is_playing(): await _anim_player.animation_finished
	if toggle_on: _anim_player.play(ANIM_OPEN_PROPERTIES)
	else: _anim_player.play(ANIM_OPEN_PROPERTIES, -1.0, -1.0, true)

func _update_arrows_visiblity()-> void:
	if not visible: return
	if not star or _map.revealed_indicators.is_empty():
		_button_computer_left.toggle_disabled(true)
		_button_computer_right.toggle_disabled(true)
		return
	if _map.selected_indicator_index == 0:
		_button_computer_left.toggle_disabled(true)
	else:
		_button_computer_left.toggle_disabled(false)
	if _map.selected_indicator_index >= _map.revealed_indicators.size() - 1:
		_button_computer_right.toggle_disabled(true)
	else:
		_button_computer_right.toggle_disabled(false)

func _update_select_visibility()-> void:
	if not visible: return
	if ctxt.global_info.star == star or ctxt.global_info.destination_star == star or star == null:
		_button_computer_select.toggle_disabled(true)
	else: _button_computer_select.toggle_disabled(false)

func _set_destination()-> void:
	if star: ctxt.global_info.destination_star = star

func _on_star_reached()-> void:
	# Set new star
	if ctxt.global_info.destination_star:
		ctxt.global_info.star = ctxt.global_info.destination_star
		ctxt.global_info.star.is_explored = true
		ctxt.global_info.clear_destination()
	# Clear map
	star = null
	_set_star_texture()
	_update_select_visibility()

func _show_next_star():
	if not visible: return
	if _map.selected_indicator_index + 1 >= _map.revealed_indicators.size()\
		and not _map.revealed_indicators.is_empty(): 
		return
	_map.selected_indicator_index += 1
	var ind: StarIndicator = _map.revealed_indicators[_map.selected_indicator_index]
	star = ind.star
	Events.map.star_selected.emit(star, _map.get_indicator_normalized_position(ind))
	Events.map.updated_screen.emit()
	_update_arrows_visiblity()
	_update_select_visibility()

func _show_prev_star():
	if not visible: return
	if _map.selected_indicator_index -1 < 0 \
		and not _map.revealed_indicators.is_empty(): 
		return
	_map.selected_indicator_index -= 1
	var ind: StarIndicator = _map.revealed_indicators[_map.selected_indicator_index]
	star = ind.star
	Events.map.star_selected.emit(star, _map.get_indicator_normalized_position(ind))
	Events.map.updated_screen.emit()
	_update_arrows_visiblity()
	_update_select_visibility()

var _lumin_cancel_token: Funky.CancellationToken
func _on_lumin_state_changed()-> void:
	if _lumin_cancel_token: _lumin_cancel_token.is_canceled = true
	_lumin_cancel_token = Funky.CancellationToken.new()
	if not visible: _label_lumin_state.text = str((LuminosityMeter.State.keys())[lumin_meter.state])
	else:
		ctxt.funky.write_cascading_text(
			_label_lumin_state,
			str((LuminosityMeter.State.keys())[lumin_meter.state]),
			0.025, _lumin_cancel_token, Events.map.device_state_character_written
		)
	

var _fone_cancel_token: Funky.CancellationToken
func _on_dock_state_changed()-> void:
	var text: String = str(FoneDock.State.find_key(fone_dock.state))
	match fone_dock.state:
		FoneDock.State.READY, FoneDock.State.DISABLED:
			if fone_dock.state == FoneDock.State.READY and star.is_signal_echo_scanned:
				text = 'CALLED'
	if _fone_cancel_token: _fone_cancel_token.is_canceled = true
	_fone_cancel_token = Funky.CancellationToken.new()
	if not visible: _label_dial_state.text = text
	else: ctxt.funky.write_cascading_text(_label_dial_state, text, 0.025, _fone_cancel_token, Events.map.device_state_character_written)

func _on_in_call_changed(in_call: bool)-> void:
	if in_call:
		_star_animator.play('echo')
		Events.map.updated_screen.emit()
	else:
		_star_animator.play('RESET')
		Events.map.updated_screen.emit()

var _scope_cancel_token: Funky.CancellationToken
func _on_scope_state_changed(prev_state: TimeScope.State)-> void:
	if _scope_cancel_token: _scope_cancel_token.is_canceled = true
	_scope_cancel_token = Funky.CancellationToken.new()
	if not visible: _label_scope_state.text = str((TimeScope.State.keys())[time_scope.state])
	else: 
		ctxt.funky.write_cascading_text(
			_label_scope_state,
			str((TimeScope.State.keys())[time_scope.state]),
			0.025, _scope_cancel_token, Events.map.device_state_character_written
		)

#

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
