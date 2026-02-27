class_name TabCable extends Control

@export var tab: Control
var tabs_manager: TabsManager

func _activate_tab()-> void:
	tabs_manager.switch_to_tab(tab)
