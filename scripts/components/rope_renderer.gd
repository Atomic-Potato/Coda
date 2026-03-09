# i have followed this blog mainly but modified it quite heavily:
# https://blog.devgenius.io/verlet-integration-simulating-rope-physics-in-unity-b4f0ffde38fb

class_name RopeRenderer extends Node

class VerletNode:
	## Position
	var pos: Vector2
	## Previous Position
	var pos_prev: Vector2

@export var _nodes_count: int = 20
@export var _distance_between_nodes: float = 4
@export var _gravit_scale: float = 9.8
@export_range(1, 100) var _rope_stiffness: int = 1
@export_category('Componenets')
@export var _line_renderer: Line2D
@export var has_startpoint: bool = true
@export var start_point: Control
@export var has_endpoint: bool = true
@export var end_point: Control
@export_category('Endpoint Texture')
@export var end_point_texture_rotator_parent: Control # gosh wtf is this name
@export var end_point_texture_rotator: Control
@export var end_point_texture: TextureRect

var _nodes: Array[VerletNode]
var extra_node_distance: float:
	set(v):
		extra_node_distance = 0 if v < 0 else v 

func _ready():
	var end_position: Vector2 = end_point.global_position if end_point \
		else start_point.global_position + Vector2.DOWN * 10
	
	for i in range(_nodes_count):
		var postion: Vector2 = Vector2(
			lerp(start_point.global_position.x, end_position.x, float(i)/float(_nodes_count-1)),
			lerp(start_point.global_position.y, end_position.y, float(i)/float(_nodes_count-1))
		)
		var node: VerletNode = VerletNode.new()
		node.pos = postion
		node.pos_prev = postion
		_nodes.append(node)

func _process(_delta):
	_update_end_point_texture()

func _physics_process(delta: float):
	_update_nodes_positions(delta)
	for i in range(_rope_stiffness):
		_fix_nodes_positions()
		if has_startpoint: _nodes[0].pos = start_point.global_position
		if has_endpoint: _nodes[_nodes.size()-1].pos = end_point.global_position
	_render()

func _update_nodes_positions(delta: float) -> void:
	## x_n+1 = 2x_n - x_n-1 + acceleration(x_n) * delta_t^2
	var gravity := Vector2.DOWN * _gravit_scale

	for i in range(0, _nodes.size()):
		var current := _nodes[i].pos
		var velocity := (current - _nodes[i].pos_prev) * 0.999

		_nodes[i].pos = current + velocity + gravity * delta * delta
		_nodes[i].pos_prev = current

func _fix_nodes_positions()-> void:
	for i in range(0, _nodes.size() - 1):
		var d1: Vector2 = _nodes[i+1].pos - _nodes[i].pos
		var d2: float = d1.length()
		if d2 == 0.0: continue
		var d3: float = (d2 - (_distance_between_nodes + extra_node_distance)) / d2
		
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

func get_end_point_position()-> Vector2:
	if _nodes.is_empty(): 
		push_warning('Rope renderer is empty')
		return Vector2.ZERO
	return _nodes[_nodes.size()-1].pos

func get_end_point_direction()-> Vector2:
	if _nodes.size() < 2: 
		push_warning('Rope too small')
		return Vector2.ZERO
	return (_nodes[_nodes.size() - 1].pos - _nodes[_nodes.size() - 2].pos).normalized()

func get_rope_max_length()-> float:
	return (_distance_between_nodes + extra_node_distance) * (_nodes.size() - 1)

func _update_end_point_texture()-> void:
	if has_endpoint or not end_point_texture: return
	var end_position: Vector2 = get_end_point_position() #\
		#+ get_end_point_direction() * (end_point_texture.size.y - 1)
	if end_position.distance_squared_to(end_point_texture_rotator.global_position) > 2:
		end_point_texture_rotator_parent.global_position = end_position
	end_point_texture_rotator.rotation = get_end_point_direction().angle() + deg_to_rad(90)
