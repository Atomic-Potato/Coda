class_name TabsManager extends Control

## Creates an array from the TabButton children. The first button is the default tab.
@export var _tab_buttons_parent: Control
var _current_active_tab: Control
var _tab_buttons: Array[TabButton]

func _ready():
	for tab_button: TabButton in _tab_buttons_parent.get_children():
		tab_button.tab.hide()
		tab_button.tabs_manager = self
		_tab_buttons.append(tab_button)
	if not _tab_buttons.is_empty(): switch_to_tab(_tab_buttons[0].tab)

func switch_to_tab(tab: Control)-> void:
	if _current_active_tab: _current_active_tab.hide()
	_current_active_tab = tab
	tab.show()
