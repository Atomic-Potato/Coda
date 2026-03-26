## NOTE: i know its the same as ship button, but i aint redoing all of the kepad buttons ffs

class_name KeypadButton extends Button


@export var can_panic: bool = true
@export var value: int

var _is_panicing: bool
signal key_pressed(KeypadButton)

var _is_mouse_hover: bool

func _ready():
	Events.panic.connect(_panic)
	pressed.connect(func(): key_pressed.emit(self))
	mouse_entered.connect(func(): _is_mouse_hover = true)
	mouse_exited.connect(func(): _is_mouse_hover = false)


func _process(_delta):
	_on_mouse_hover()

func _panic(toggled_on: bool) -> void:
	if not can_panic: return
	if toggled_on and _is_panicing: return
	
	_is_panicing = toggled_on
	if toggled_on:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		toggle_mode = true
		_run_panic_loop()
	else:
		mouse_filter = Control.MOUSE_FILTER_STOP
		toggle_mode = false
		set_pressed_no_signal(false)

func _run_panic_loop() -> void:
	while _is_panicing:
		await get_tree().create_timer(randf_range(0, 0.75)).timeout
		if not _is_panicing: break
		set_pressed_no_signal(true)

		await get_tree().create_timer(randf_range(0, 0.75)).timeout
		if not _is_panicing: break
		set_pressed_no_signal(false)

var _prev_pressed: bool
func _on_mouse_hover()-> void:
	if _is_mouse_hover:
		if Input.is_action_pressed("tap_alt"):
			toggle_mode = true
			button_pressed = true
		elif Input.is_action_just_released("tap_alt"):
			toggle_mode = true
			button_pressed = true
			pressed.emit()
		else:
			toggle_mode = false
	else:
		toggle_mode = false
	_prev_pressed = button_pressed
	pass

## idk i don need it no more
#func _gui_input(event):
	#if event is InputEventMouseButton:
		#if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			#toggle_mode = true
			#button_pressed = true
			#pressed.emit()
		#else:
			#toggle_mode = false

func toggle_disabled(toggled_on: bool)-> void:
	disabled = toggled_on
