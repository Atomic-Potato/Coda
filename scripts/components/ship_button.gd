class_name ShipButton extends Control

@export var can_panic: bool = true

@export_category('No touchy!')
@export var button: Button
@export var _light: Light
@export var _is_switch: bool

var _is_panicing: bool
signal button_down
## NOTE: Honestly chief, i only use this to put a different sound when the button actually does something
var is_high: bool = true

var _prev_frame_pressed: bool

func _ready():
	if not button:
		for child: Node in get_children():
			if child is Button: 
				button = child
				break
	Events.panic.connect(_panic)
	button.button_down.connect(button_down.emit)
	button.toggled.connect(func(x): Events.switch_changed_state.emit())
	if not button.toggle_mode:
		button.button_down.connect(func(): 
			#print(name, ' down')
			Events.button_changed_state.emit(is_high))
		
		button.button_up.connect(func(): 
			#print(name,':',button.name, ' up, disabled: ', str(button.disabled))
			## NOTE: theres an issue with this signal being emitted even when disabled
			if not button.disabled and _prev_frame_pressed == button.button_pressed: 
				Events.button_changed_state.emit(is_high)
		)

func _delayed_process()-> void:
	while true:
		_prev_frame_pressed = button.button_pressed
		await get_tree().process_frame
		await get_tree().process_frame


func _panic(toggled_on: bool) -> void:
	if not can_panic: return
	if toggled_on and _is_panicing: return
	
	_is_panicing = toggled_on
	if toggled_on:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.toggle_mode = true
		_run_panic_loop()
	else:
		mouse_filter = Control.MOUSE_FILTER_STOP
		button.toggle_mode = false
		button.set_pressed_no_signal(false)

func _run_panic_loop() -> void:
	while _is_panicing:
		await get_tree().create_timer(randf_range(0, 0.75)).timeout
		if not _is_panicing: break
		button.set_pressed_no_signal(true)

		await get_tree().create_timer(randf_range(0, 0.75)).timeout
		if not _is_panicing: break
		button.set_pressed_no_signal(false)

func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			button.toggle_mode = true
			button.button_pressed = true
			button.pressed.emit()
		else:
			button.toggle_mode = false

func toggle_disabled(toggled_on: bool)-> void:
	button.disabled = toggled_on
	if toggled_on:
		if _light:
			_light.set_brightness(0)
	else:
		if _light:
			_light.set_brightness(1)
