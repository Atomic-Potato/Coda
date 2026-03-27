class_name MrPotato extends Node2D

@export var sprite: AnimatedSprite2D
@export var speed_range: Vector2 =  Vector2(1, 10)
@export var rotation_speed_range: Vector2 =  Vector2(1, 10)

var _speed: float
var _rotation_speed: float
var _direction: Vector2
var _rotation_direction: float = 1

func _ready():
	sprite.play('default')
	_speed = randf_range(speed_range.x, speed_range.y)
	_rotation_speed = randf_range(rotation_speed_range.x, rotation_speed_range.y)
	global_position = Vector2(256/2, 192/2)
	_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()

func _physics_process(delta):
	global_position += _direction * _speed * delta
	rotation_degrees += _rotation_direction * _rotation_speed * delta
	
	if global_position.x < 0 or global_position.x > 255: 
		_direction.x *= -1
		_rotation_direction *= -1
	if global_position.y < 0 or global_position.y > 191: 
		_direction.y *= -1
		_rotation_direction *= -1
