class_name Tab extends Control

@export_category('Computer Buttons')
@export var _button_computer_left: ShipButton
@export var _button_computer_right: ShipButton
@export var _button_computer_select: ShipButton

func on_show_tab()-> void: pass
func on_hide_tab()-> void:
	_button_computer_left.toggle_disabled(true)
	_button_computer_right.toggle_disabled(true)
	_button_computer_select.toggle_disabled(true)
	
