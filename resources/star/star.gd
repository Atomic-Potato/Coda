class_name Star extends Resource

enum Type{
	OBJECT,
	SUN,
	BLACK_HOLE,
}

enum Luminosity{
	NONE, LOW, MEDIUM, HIGH
}

@export var name: String
@export var entry_sequence_scene: PackedScene
var entry_sequence: Sequence

@export_category("Properties")
@export var type: Type
@export var lumin: Luminosity
@export var signal_sfx: AudioStream
@export_range(0, 100)
var frequency: float
@export_range(0, 100)
var amplitude: float
## is only applied if the type is Sun
@export var energy: int

@export_category("Textures")
@export var texture_large_variant: CompressedTexture2D
@export var texture_medium_variant: CompressedTexture2D
@export var texture_small_variant: CompressedTexture2D

var is_explored: bool
var is_luminosity_scanned: bool
var is_signal_echo_scanned: bool
var is_energy_scanned: bool
