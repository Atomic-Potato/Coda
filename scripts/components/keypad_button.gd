class_name KeypadButton extends ShipButton

@export var value: int

signal key_pressed(KeypadButton)

func _ready():
	super._ready()
	button.pressed.connect(func(): key_pressed.emit(self))
