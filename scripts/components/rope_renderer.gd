class_name RopeRenderer extends Node

class VerletNode:
	## Position
	var pos: Vector2
	## Previous Position
	var pos_prev: Vector2

@export var _nodes_count: int = 20
@export var _distance_between_nodes: int = 4
@export var _gravit_scale: float = 9.8
@export_range(1, 100) var _rope_stiffness: int = 1
@export_category('Componenets')
@export var _line_renderer: Line2D
@export var start_point: Node2D
@export var end_point: Node2D

var _nodes: Array[VerletNode]

func _ready():
	for i in range(_nodes_count):
		var postion: Vector2 = Vector2(
			lerp(start_point.position.x, end_point.position.x, float(i)/float(_nodes_count-1)),
			lerp(start_point.position.y, end_point.position.y, float(i)/float(_nodes_count-1))
		)
		var node: VerletNode = VerletNode.new()
		node.pos = postion
		node.pos_prev = postion
		_nodes.append(node)

func _process(delta):
	end_point.position = get_viewport().get_mouse_position()
	pass

func _physics_process(delta: float):
	_update_nodes_positions(delta)
	for i in range(_rope_stiffness):
		_fix_nodes_positions()
		_nodes[0].pos = start_point.position
		_nodes[_nodes.size()-1].pos = end_point.position
	_render()
	#var string: String
	#for node: VerletNode in _nodes:
		#string += str(node.pos) + ' '
	#print(string)
	pass

func _update_nodes_positions(delta: float) -> void:
	## x_n+1 = 2x_n - x_n-1 + acceleration(x_n) * delta_t^2
	var gravity := Vector2.DOWN * _gravit_scale

	for i in range(0, _nodes.size() - 1):
		var current := _nodes[i].pos
		var velocity := (current - _nodes[i].pos_prev) * 0.999

		_nodes[i].pos = current + velocity + gravity * delta * delta
		_nodes[i].pos_prev = current

func _fix_nodes_positions()-> void:
	for i in range(0, _nodes.size() - 1):
		var d1: Vector2 = _nodes[i+1].pos - _nodes[i].pos
		var d2: float = d1.length()
		if d2 == 0.0: continue
		var d3: float = (d2 - _distance_between_nodes) / d2
		
		_nodes[i].pos += .5 * d1 * d3
		_nodes[i+1].pos -= .5 * d1 * d3

func _render()-> void:
	if _line_renderer.points.is_empty():
		_line_renderer.points.clear()
		for i in range(_nodes.size()):
			_line_renderer.add_point(_nodes[i].pos, i)
	else:
		for i in range(_nodes.size()):
			_line_renderer.set_point_position(i, _nodes[i].pos)





func dummy():pass
