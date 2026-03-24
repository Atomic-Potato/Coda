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
@export var texture_size: Vector2 = Vector2(0.5, 1):
    set(v):
        texture_size = v
        if _outer_mesh and _inner_mesh:
            if _outer_mesh.mesh is SphereMesh:
                (_inner_mesh.mesh as SphereMesh).radius = v.x
                (_inner_mesh.mesh as SphereMesh).height = v.y
                (_outer_mesh.mesh as SphereMesh).radius = v.x
                (_outer_mesh.mesh as SphereMesh).height = v.y
            elif _outer_mesh.mesh is BoxMesh:
                (_inner_mesh.mesh as BoxMesh).size.x = v.x
                (_inner_mesh.mesh as BoxMesh).size.y = v.y
                (_outer_mesh.mesh as BoxMesh).size.x = v.x
                (_outer_mesh.mesh as BoxMesh).size.y = v.y
@export var border_radius: float = .15:
    set(v):
        border_radius = v
        _outer_mesh.scale = Vector2(1.0 + v, 1.0 + v)
@export var can_panic: bool = true
var is_panicing: bool

@export var blink_speed: float = 1.5
@export var is_blink_on_ready: bool = true:
    set (v):
        is_blink_on_ready = v
        if not v: _anim_player.stop()

@export var has_blink_sound: bool = true

@export_category("No touching!")
@export var _anim_player: AnimationPlayer
@export var _inner_mesh: MeshInstance2D
@export var _outer_mesh: MeshInstance2D

var _brightness_before_panic: float
var _visibility_before_panic: float

func _ready():
    brightness = brightness # makes sure to apply the scale
    if is_blink_on_ready:
        _anim_player.play(ANIM_BLINK, -1, blink_speed)
    if not Engine.is_editor_hint():
        Events.panic.connect(_panic)

var _blink_token: Funky.CancellationToken
func blink():
    if _blink_token: _blink_token.is_canceled = true
    _blink_token = Funky.CancellationToken.new()
    _blink_helper(_blink_token)
func _blink_helper(token: Funky.CancellationToken)-> void:
    if is_panicing: return
    await get_tree().create_timer(randf() * 1).timeout
    if token.is_canceled: return
    _anim_player.play(ANIM_BLINK, -1, blink_speed)
    


var _token: Funky.CancellationToken
## Sets the brightness value and stops any animations
func set_brightness(value: float, interpolate: bool = true, time: float = .25)-> void:
    if _token: _token.is_canceled = true
    _token = Funky.CancellationToken.new()
    _set_brightness_helper(value, interpolate, time, _token)
    
func _set_brightness_helper(value: float, interpolate: bool, time: float, token: Funky.CancellationToken)-> void:
    if is_panicing: return
    
    if _anim_player.is_playing(): _anim_player.pause()
    if not interpolate:
        brightness = value
    else:
        var value_initial: float = brightness
        var t: float = 0
        var time_start: float = Time.get_ticks_msec() 
        while t < 1:
            if token.is_canceled: return
            t = remap(Time.get_ticks_msec(), time_start, time_start + time * 1000, 0, 1)
            t = clamp(t, 0, 1)
            brightness = lerp(value_initial, value, t)
            await get_tree().process_frame

## NOTE: this is is to avoid emitting again when the animation ping pongs
var _emit_pong: int = 0
func _emit_light_blink()-> void:
    if not has_blink_sound: return
    if _emit_pong == 0: _emit_pong += 1
    else: 
        _emit_pong -= 1
        return
    #print(name, ' blinked') 
    Events.light_blink.emit()

func _panic(toggled_on: bool):
    if not can_panic: return
    is_panicing = toggled_on
    if toggled_on:
        await get_tree().create_timer(randf_range(0, .5)).timeout
        _anim_player.play(ANIM_PANIC)
    else:
        if not can_panic: return
        set_brightness(0, false)
        #await get_tree().create_timer(randf_range(0, .5)).timeout
