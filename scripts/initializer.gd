extends Node

@export var context: Context

func _ready():
	_initialize(self)

func _initialize(node: Node)-> void:
	for child in node.get_children(true):
		_initialize(child)
	if node.has_method("initialize"):
		print(node.name)
		node.initialize(context)
