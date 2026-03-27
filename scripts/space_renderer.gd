class_name SpaceRenderer extends Control

@export var _texture_rect: TextureRect

func _ready():
	GlobalInfo.space_parent_node = self
	Events.energy_dashboard.launch_covered_screen.connect(_render_destination)

func _render_destination()-> void:
	_texture_rect.texture = GlobalInfo.destination_galaxy.texture_large \
		if GlobalInfo.destination_galaxy else \
		GlobalInfo.destination_star.texture_large_variant
