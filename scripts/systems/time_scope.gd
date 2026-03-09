class_name TimeScope extends Control

@export var frequency_range: Vector2 = Vector2(0, PI)
@export var amplitude_range: Vector2 = Vector2(0,9)
@export_category('Components')
@export var _sine_wave: FunctionDrawer
@export var _frequency_handle: HSlider
@export var _amplitude_handle: VSlider
@export var _wave_animator: AnimationPlayer

func _ready():
	_frequency_handle.value_changed.connect(_on_frequency_update)
	_amplitude_handle.value_changed.connect(_on_amplitude_update)
	_on_frequency_update(_frequency_handle.value)
	_on_amplitude_update(_amplitude_handle.value)

func _process(_delta):
	if Input.is_action_just_pressed('tap'):
		_wave_animator.play('flicker_on', -1, 3)
	pass

func _on_frequency_update(value: float)-> void:
	_sine_wave.frequency = remap(value,
		_frequency_handle.min_value, _frequency_handle.max_value,
		frequency_range.x, frequency_range.y)

func _on_amplitude_update(value: float)-> void:
	_sine_wave.amplitude = remap(value,
		_amplitude_handle.min_value, _amplitude_handle.max_value,
		amplitude_range.x, amplitude_range.y)
