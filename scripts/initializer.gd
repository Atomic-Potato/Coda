extends Node

## All children (recursive) of this node will have their context injected 
@export var initializer: Node
@export var context: Context

func _ready():
	for child in get_children(true):
		if child.has_method("initialize"):
			child.initialize(context)
