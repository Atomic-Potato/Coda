class_name Galaxy extends Resource

@export var name: StringName
@export var texture: CompressedTexture2D
@export var station_sprite: PackedScene 
@export var sectors: int 
@export var required_cores: int
@export var dead_stars_count: int
## Contains stars resources
@export var custom_stars: Array[PackedScene]
