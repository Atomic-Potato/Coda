@tool
class_name Light extends Node2D

const ANIM_PANIC: StringName = 'blink_fast'
const ANIM_BLINK: StringName = 'blink'
const ANIM_BLINK_FAST: StringName = 'blink_fast'

## Use set_brightness() to change this value
@export_range(0, 1, .01) var brightness: float:
	set(v):
		brightness = v
		scale.x = lerpf(scale_range.x, scale_range.y, v)
		scale.y = lerpf(scale_range.x, scale_range.y, v)

@export var scale_range: Vector2 = Vector2(0, 10):
	set(v):
		scale_range = v
		brightness = brightness
@export var border_radius: float = .15:
	set(v):
		border_radius = v
		_outer_mesh.scale = Vector2(1.0 + v, 1.0 + v)
@export var can_panic: bool = true
@export_category("No touching!")
@export var _anim_player: AnimationPlayer
@export var _outer_mesh: MeshInstance2D

var _brightness_before_panic: float
var _visibility_before_panic: float

func _ready():
	brightness = brightness # makes sure to apply the scale
	_anim_player.play(ANIM_BLINK)
	Events.panic.connect(_panic)
	Events.panic_stop.connect(_panic_stop)

func blink():
	_anim_player.play(ANIM_BLINK)

## Sets the brightness value and stops any animations
func set_brightness(value: float, interpolate: bool = true, time: float = .25)-> void:
	if _anim_player.is_playing(): _anim_player.pause()
	if not interpolate:
		brightness = value
	else:
		var value_initial: float = brightness
		var t: float = 0
		var time_start: float = Time.get_ticks_msec() 
		while t < 1:
			t = remap(Time.get_ticks_msec(), time_start, time_start + time * 1000, 0, 1)
			t = clamp(t, 0, 1)
			brightness = lerp(value_initial, value, t)
			await get_tree().process_frame

func _panic():
	if not can_panic: return
	_brightness_before_panic = brightness
	_visibility_before_panic = visible
	await get_tree().create_timer(randf_range(0, .5)).timeout
	show()
	_anim_player.play(ANIM_PANIC)

func _panic_stop():
	if not can_panic: return
	await get_tree().create_timer(randf_range(0, .5)).timeout
	_anim_player.stop()
	brightness = _brightness_before_panic
	visible = _visibility_before_panic
