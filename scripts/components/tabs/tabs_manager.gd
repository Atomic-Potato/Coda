class_name TabsManager extends Control

## Creates an array from the TabButton children. The first cable is the default tab.
@export var _tab_cables_parent: Control
@export var cable_input_hitbox: Control
@export var input_docking_position: Control
var current_active_tab: Control
var _tab_cables: Array[TabCable]

func _ready():
	if not _tab_cables_parent:
		print('TODO: Fix tabs manager')
		return
	for tab_cable: TabCable in _tab_cables_parent.get_children():
		tab_cable.tab.hide()
		tab_cable.tabs_manager = self
		_tab_cables.append(tab_cable)
	if not _tab_cables.is_empty(): switch_to_tab(_tab_cables[0].tab, _tab_cables[0])

func switch_to_tab(tab: Control, tab_cable: TabCable)-> void:
	if tab == current_active_tab: return
	if current_active_tab: current_active_tab.hide()
	current_active_tab = tab
	tab.show()
	for cable: TabCable in _tab_cables:
		if cable != tab_cable: cable.unplug_cable()

func toggle_buttons_activity(toggle_on: bool)-> void:
	for cable: TabCable in _tab_cables:
		cable.disabled = not toggle_on

func toggle_tabs_visibility(visible_on: bool)-> void:
	for cable: TabCable in _tab_cables:
		cable.tab.visible = visible_on
