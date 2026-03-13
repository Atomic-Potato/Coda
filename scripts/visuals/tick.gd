class_name Tick extends Control

@export var animate_on_ready: bool = true
@export var _animator: AnimationPlayer
@export var _color_rect: ColorRect

signal instantiated
func _ready():
	_ready_delayed()

func _ready_delayed():
	if animate_on_ready:
		_animator.play('ready')
		await _animator.animation_finished
	else:
		_color_rect.scale.y = 1
	instantiated.emit()

func obliterate():
	_animator.play_backwards('ready')
	await _animator.animation_finished
	queue_free()
