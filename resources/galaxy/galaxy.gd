class_name Galaxy extends Resource

@export var name: StringName
@export var entry_sequence_scene: PackedScene
var entry_sequence: Sequence
@export_category('Properties')
@export var texture_medium: CompressedTexture2D
@export var texture_large: CompressedTexture2D
## Works best if u choose an even value
@export var sectors: int 
@export var required_cores: int
@export var dead_stars_count: int
## Contains stars resources
@export var custom_stars: Array[Star]

signal state_changed(state: Galaxy.State, prev_state: Galaxy.State)
## This state is to be controlled from outside
var state: State:
	set(v):
		if v == state: 
			push_warning('galaxy.gd: Not needed galaxy state change')
			return
		var prev: State = state
		state = v
		state_changed.emit(v, prev)

enum State{
	UNREACHABLE,
	REACHABLE,
	VISITED
}
