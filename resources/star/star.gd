class_name Star extends Resource

enum Type{
	BLACK_HOLE,
	SUN,
	ANOMALY,
	PLANET,
	DEAD_PLANET, # Randomized
}

@export var name: String

@export_category("Properties")
@export var luminosity: int
@export var signal_echo: int
@export var time_modulation: int
@export var energy: int

@export_category("Textures")
@export var texture_large_variant: CompressedTexture2D
@export var texture_medium_variant: CompressedTexture2D
@export var texture_small_variant: CompressedTexture2D

var is_explored: bool
var is_luminosity_scanned: bool
var is_signal_echo_scanned: bool
var is_energy_scanned: bool
