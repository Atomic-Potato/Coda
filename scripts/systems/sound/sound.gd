class_name Sound extends Node

## Unfortunately I could not figure out a way to automate this, so u have to specify sowy >-<
@export var is_looped: bool = false
## NOTE: if the node is not visible, then the sound will be muted
@export_range(-80, 24) var volume_db: float = 0
@export_range(0.01, 4) var pitch_scale: float = 1
## The pictch_scale will be the center of this +/- value, 
## and it should be coded in the audio player what to do with this value.
## Also check the non exported variables for pitch_min and pitch_max
@export_range(0, 0.99) var pitch_escalation_range: float = 0
## Setting this to 1 sets no randomness
@export_range(1, 16) var random_pitch: float = 1.1
## Setting this to 1 sets no randomness
@export_range(1, 40) var random_volume_offset_db: float = 6
@export var fade_in: bool = false
@export var fade_in_rate: float =  1:
	set(v): fade_in_rate = clamp(v, 0, abs(v)) # basically keeps v positive
@export var fade_out: bool = false
@export var fade_out_rate: float = 1:
	set(v): fade_out_rate = clamp(v, 0, abs(v)) # basically keeps v positive
	
@export var delay_till_next_play_ms: int = 0
## maximum distance from which audio is still hearable
@export var max_distance: float = 2000
@export var bus: Bus
@export var streams: Array[AudioStream]

enum Bus{
	Master, Background, Music, Ambient, Phone
}

var guid: int
var player_instances: Array[AudioStreamPlayer2D]
var last_play_time_ms: int

var pitch_min: float:
	get: return clamp(pitch_scale - pitch_escalation_range, 0.01, 4)
	set(v): v # bleh :p
var pitch_max: float:
	get: return clamp(pitch_scale + pitch_escalation_range, 0.01, 4)
	set(v): v # bleh :p
	
func _ready():
	guid = ctxt.global_info.get_guid()
	

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
