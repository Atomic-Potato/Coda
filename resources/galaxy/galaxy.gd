class_name Galaxy extends Resource

@export var name: StringName
@export var texture_medium: CompressedTexture2D
@export var texture_large: CompressedTexture2D
@export var sectors: int 
@export var required_cores: int
@export var dead_stars_count: int
## Contains stars resources
@export var custom_stars: Array[Star]
