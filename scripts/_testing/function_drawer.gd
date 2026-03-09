@tool
class_name FunctionDrawer extends Node2D


@export var accuracy: int = 25:
	set(v):
		accuracy = v
		_init_line()
		_draw_sine()
@export var amplitude: float = 10:
	set(v):
		amplitude = v
		_draw_sine()
@export var length: float = 256:
	set(v):
		length = v
		_draw_sine()
@export_range(0, PI)
var frequency: float = .1:
	set(v):
		frequency = v
		_draw_sine()

@export var displacement_speed: float = 1
var displacement: Vector2:
	set(v):
		displacement = v
		_draw_sine()

## Make sure to have at least 2 points as start and end points
@export var line: Line2D
@export var color: Color:
	set(v):
		color = v
		if line: line.default_color = v

func _ready():
	_init_line()
func _process(delta):
	displacement.x += delta * displacement_speed

func _draw_sine()-> void:
	for i in range(accuracy+1):
		var t = remap(i, 0, accuracy, 0, 1)
		var point: Vector2
		point.x = lerpf(0, length, t)
		point.y = amplitude * sin((point.x + displacement.x) * frequency) + displacement.y
		line.set_point_position(i, point)

func _init_line()-> void:
	line.clear_points()
	for i in range(accuracy + 1):
		line.add_point(Vector2.ZERO)




#
