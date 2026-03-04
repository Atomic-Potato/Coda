class_name TeenyTinyStar extends Control

const ANIM_FLASH: StringName = 'flash'
const ANIM_IDLE: StringName = 'idle'

@export var _sprite: AnimatedSprite2D

func _ready():
	_forge()

func _forge()-> void:
	_sprite.play(ANIM_FLASH)
	await _sprite.animation_finished
	await get_tree().create_timer(randf_range(0, 2)).timeout
	_sprite.play(ANIM_IDLE)
