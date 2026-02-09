class_name TabButton extends Button

@export var tab: Control
var tabs_manager: TabsManager

func _ready():
	button_up.connect(_activate_tab)

func _activate_tab()-> void:
	tabs_manager.switch_to_tab(tab)
