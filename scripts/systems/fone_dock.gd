class_name FoneDock extends Control

@export var _label: Label
@export var _max_numbers_length: int = 3
@export var _keypad_grid: GridContainer

var _keys: Array[KeypadButton]

func _ready():
	_label.text = ''
	for child: KeypadButton in _keypad_grid.get_children(): 
		_keys.append(child)
		child.key_pressed.connect(_on_key_pressed)

func _on_key_pressed(key: KeypadButton)-> void:
	if key.value >= 0:
		_label.text += str(key.value)
		if _label.text.length() > _max_numbers_length:
			_label.text = _label.text.trim_prefix(_label.text[0])
	else:
		if key.value == -1: _label.text = ''
		elif key.value == -2: print('TODO: Implement signal echo')
