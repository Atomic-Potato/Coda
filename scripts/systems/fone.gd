class_name Fone extends Control

@export var _hitbox: Control
@export_category('Docking Stuff')
## The hitbox to hang the fone again
@export var _dock_hitbox: Control
@export var _docked_parent: Control
@export var _undocked_parent: Control
@export var _docked_position: Control
@export var animator: AnimationPlayer
@export_category('Rope Stuff')
@export var _rope_renderer: RopeRenderer
@export var _rotation_parent: Control
@export_category('Textures')
@export var _texture_rect: TextureRect
@export var _texture_docked: CompressedTexture2D
@export var _texture_undocked: CompressedTexture2D
@export_category('Keypad Hovering')
@export var _keypad: Control
@export var _keypad_hover_offset: Vector2 = Vector2(0, 6)

signal state_changed
var state: State:
    set(v):
        state = v
        state_changed.emit()
enum State{
    DOCKED,
    JUST_GRABED,
    JUST_RELEASED,
    GRABBED,
    RELEASED,
    GRABBED_OVER_KEYPAD
}

func _ready():
    _texture_rect.texture = _texture_docked
    state = State.DOCKED

func _process(_delta):
    _select_state()
    _execute_state_logic()

func _select_state()-> void:
    if state == State.DOCKED or state == State.RELEASED:
        if Funky.is_mouse_over(_hitbox) and Input.is_action_just_pressed("tap"):
            state = State.JUST_GRABED
    else:
        if state == State.JUST_GRABED and Input.is_action_pressed("tap"):
            state = State.GRABBED
        elif state == State.GRABBED or state == State.GRABBED_OVER_KEYPAD:
            if Input.is_action_just_released("tap"):
                if Funky.is_mouse_over(_dock_hitbox):
                    state = State.DOCKED
                else:
                    state = State.JUST_RELEASED
            elif Input.is_action_pressed("tap"):
                if Funky.is_mouse_over(_keypad):
                    state = State.GRABBED_OVER_KEYPAD
                else:
                    state = State.GRABBED
        else:
            state = State.RELEASED

func _execute_state_logic()-> void:
    match state:
        State.DOCKED:
            if not Input.is_action_just_released("tap") \
                or get_parent() == _docked_parent:
                return
            # reparrenting
            get_parent().remove_child(self)
            _docked_parent.add_child(self)
            # positioning
            global_position = _docked_position.global_position
            # fixing rope
            _rope_renderer.has_endpoint = true
            _rotation_parent.rotation = 0
            # texture
            _texture_rect.texture = _texture_docked
        State.JUST_GRABED:
            # reparrenting
            get_parent().remove_child(self)
            _undocked_parent.add_child(self)
            # fixing rope
            _rope_renderer.has_endpoint = true
            _rotation_parent.rotation = 0
            # texture
            _texture_rect.texture = _texture_undocked
        State.JUST_RELEASED:
            pass
        State.GRABBED:
            self.global_position = get_global_mouse_position()
            _rotation_parent.rotation_degrees = 0
            # setting texture
            var texture: CompressedTexture2D = \
                _texture_docked if Funky.is_mouse_over(_dock_hitbox) else _texture_undocked
            if _texture_rect.texture != texture: _texture_rect.texture = texture
        State.RELEASED:
            _rope_renderer.has_endpoint = false
            global_position = _rope_renderer.get_end_point_position() \
                + Vector2.UP * _hitbox.size.y * .5 \
                + _rope_renderer.get_end_point_direction() * -2 # just a smol offset
            _rotation_parent.rotation = _rope_renderer.get_end_point_direction().angle() + deg_to_rad(90)
        State.GRABBED_OVER_KEYPAD:
            self.global_position = get_global_mouse_position() + _keypad_hover_offset
            _rotation_parent.rotation_degrees = -90
