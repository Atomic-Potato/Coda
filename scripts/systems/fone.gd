class_name Fone extends Control

@export var _hitbox: Control
@export_category('Docking Stuff')
## The hitbox to hang the fone again
@export var _dock_hitbox: Control
@export var _docked_parent: Control
@export var _undocked_parent: Control
@export var _docked_position: Control
@export var _keypad_area: Control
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

var _is_mouse_hovering: bool 
var _is_grabbed: bool
var _is_docked: bool

func _ready():
	_is_docked = true
	_texture_rect.texture = _texture_docked
	_hitbox.mouse_entered.connect(func(): _is_mouse_hovering = true)
	_hitbox.mouse_exited.connect(func(): _is_mouse_hovering = false)

func _process(_delta):
	## The moment fone is grabbed
	if _is_mouse_hovering and Input.is_action_just_pressed("tap"):
		_is_grabbed = true
		# reparrenting
		get_parent().remove_child(self)
		_undocked_parent.add_child(self)
		# fixing rope
		_rope_renderer.has_endpoint = true
		_rotation_parent.rotation = 0
		# texture
		_texture_rect.texture = _texture_undocked
		
	## Releasing the fone
	if _is_grabbed and Input.is_action_just_released("tap"):
		_is_grabbed = false
		_is_docked = false
		## Docking it
		pass
	
	## Moving fone around 
	if _is_grabbed and Input.is_action_pressed("tap"):
		self.global_position = get_global_mouse_position()
	
	## Dropping fone
	if not (_is_docked or _is_grabbed):
		_rope_renderer.has_endpoint = false
		global_position = _rope_renderer.get_end_point_position() \
			+ Vector2.UP * _hitbox.size.y * .5 \
			+ _rope_renderer.get_end_point_direction() * -2 # just a smol offset
		_rotation_parent.rotation = _rope_renderer.get_end_point_direction().angle() + deg_to_rad(90)
