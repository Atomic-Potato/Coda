extends Control

func _process(delta):
	rotation += rad_to_deg(.1) * delta
