extends Node

var time: float = 10

func _process(delta):
	if time > 0:
		time -= delta
	print(time)
