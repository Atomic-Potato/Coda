class_name ShipButton extends Button

@export var can_panic: bool = true

var _is_panicing: bool

func _ready():
	Events.panic.connect(_panic)
	pass

func _panic(toggled_on: bool) -> void:
	if not can_panic: return
	if toggled_on and _is_panicing: return
	
	_is_panicing = toggled_on
	if toggled_on:
		toggle_mode = true
		_run_panic_loop()
	else:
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
