class_name TabsManager extends Control

const ANIM_NO_SIGNAL: StringName = 'no_signal'
const ANIM_TAB_SWITCH: StringName = 'tab_switch'

## Creates an array from the TabButton children. The first cable is the default tab.
@export var _tab_cables_parent: Control
@export var cable_input_hitbox: Control
@export var input_docking_position: Control
@export var _activation_light: Light
@export var _screen_sprite: AnimatedSprite2D
var current_active_tab: Tab
var _tab_cables: Array[TabCable]

func _ready():
	for tab_cable: TabCable in _tab_cables_parent.get_children():
		tab_cable.tab.hide()
		tab_cable.tabs_manager = self
		_tab_cables.append(tab_cable)
	
	_activation_light.set_brightness(0)
	_screen_sprite.show()
	_screen_sprite.play(ANIM_NO_SIGNAL)
	Events.map.updated_screen.connect(_on_map_screen_update)
	_ready_delayed()

func _ready_delayed():
	await get_tree().create_timer(0.01)
	Events.map.no_signal_screen_start.emit(_screen_sprite)

func switch_to_tab(tab: Tab, tab_cable: TabCable)-> void:
	if tab == current_active_tab: return
	var previous_tab: Tab = current_active_tab
	if not tab or not tab_cable:
		if current_active_tab: 
			current_active_tab.on_hide_tab()
			current_active_tab.hide()
		current_active_tab = null
		for cable: TabCable in _tab_cables: cable.unplug_cable()
		_activation_light.set_brightness(0)
		_screen_sprite.show()
		_screen_sprite.play(ANIM_NO_SIGNAL)
		Events.map.cable_unplugged.emit()
		Events.map.no_signal_screen_start.emit(_screen_sprite)
	else:
		if current_active_tab: 
			current_active_tab.hide()
			current_active_tab.on_hide_tab()
			
		current_active_tab = tab
		tab.show()
		tab.on_show_tab()
		
		for cable: TabCable in _tab_cables:
			if cable != tab_cable: cable.unplug_cable()
		
		Events.map.cable_plugged.emit()
		_activation_light.set_brightness(1)
		
		_screen_sprite.show()
		if _screen_sprite.is_playing() and _screen_sprite.animation == ANIM_NO_SIGNAL:
			Events.map.no_signal_screen_end.emit(_screen_sprite)
		_screen_sprite.play(ANIM_TAB_SWITCH)
		Events.map.updated_screen_animtion_played.emit()
		await _screen_sprite.animation_finished
		_screen_sprite.hide()
	Events.map.tab_changed.emit(tab, previous_tab)

func toggle_buttons_activity(toggle_on: bool)-> void:
	for cable: TabCable in _tab_cables:
		cable.disabled = not toggle_on

func toggle_tabs_visibility(visible_on: bool)-> void:
	for cable: TabCable in _tab_cables:
		cable.tab.visible = visible_on

func _on_map_screen_update()-> void:
	if _screen_sprite.is_playing(): return
	_screen_sprite.show()
	_screen_sprite.play(ANIM_TAB_SWITCH)
	Events.map.updated_screen_animtion_played.emit()
	await _screen_sprite.animation_finished
	_screen_sprite.hide()
