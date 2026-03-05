extends Node


var t: float # between 0 and 1

var initial_angle: float = -90
var current_angle: float = 0
var target_angle: float = 90

func _process(delta):
	
	t += delta
	t = clamp(t, 0, 1)
	
	current_angle = lerp(initial_angle, target_angle, t)
	
	print(current_angle)
