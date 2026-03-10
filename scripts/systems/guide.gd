class_name Guide extends Control

@export var _book_animator: AnimationPlayer

func _ready():
	_book_animator.play('new')
