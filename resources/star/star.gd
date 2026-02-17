class_name Star extends Resource

enum Type{
	BLACK_HOLE,
	SUN,
	ANOMALY,
	PLANET,
	DEAD_PLANET, # Randomized
}

enum Luminosity{
	NONE, LOW, MEDIUM, HIGH
}

enum TimeDialation{
	NONE, LOW, MEDIUM, HIGH
}

@export var name: String

@export_category("Properties")
@export var lumin: Luminosity
@export var signal_sfx: AudioStream
@export var time_dialation: TimeDialation
@export var energy: int

@export_category("Textures")
@export var texture_large_variant: CompressedTexture2D
@export var texture_medium_variant: CompressedTexture2D
@export var texture_small_variant: CompressedTexture2D

var is_explored: bool
var is_luminosity_scanned: bool
var is_signal_echo_scanned: bool
var is_energy_scanned: bool
