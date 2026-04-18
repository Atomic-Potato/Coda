extends Button

func _ready():
	print(text, ' ', is_visible_in_tree())
	button_down.connect(func(): print(text))
	pass
