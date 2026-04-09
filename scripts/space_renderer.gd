class_name SpaceRenderer extends Control

@export var _texture_rect: TextureRect

func _ready():
	ctxt.global_info.space_parent_node = self
	Events.energy_dashboard.launch_covered_screen.connect(_render_destination)

func _render_destination()-> void:
	_texture_rect.texture = ctxt.global_info.destination_galaxy.texture_large \
		if ctxt.global_info.destination_galaxy else \
		ctxt.global_info.destination_star.texture_large_variant

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
