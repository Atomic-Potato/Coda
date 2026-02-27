## class_name funky
extends Node

func is_mouse_over(node: Control) -> bool:
	var local_mouse := node.get_local_mouse_position()
	return Rect2(Vector2.ZERO, node.size).has_point(local_mouse) 
