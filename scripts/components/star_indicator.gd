class_name StarIndicator extends Control

@export var _button: Button
@export var _texture_rect: TextureRect
var star: Star

func _ready():
	if star:
		_texture_rect.texture = star.texture_small_variant
