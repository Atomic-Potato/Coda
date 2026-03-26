class_name StarIndicator extends Control

@export var _button: Button
#@export var _texture_rect: TextureRect
var star: Star
signal selected_star(star: Star, indicator: StarIndicator)

func _ready():
	#if star:
		#_texture_rect.texture = star.texture_small_variant
	_button.pressed.connect(func(): selected_star.emit(star, self))
