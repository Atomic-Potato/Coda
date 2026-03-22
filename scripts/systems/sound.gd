class_name Sound extends Node

@export_range(-80, 24) var volume_db: float = 0
@export_range(0.01, 4) var pitch_scale: float = 1
@export_range(1, 16) var random_pitch: float = 1.1
@export_range(1, 40) var random_volume_offset_db: float = 6
@export var delay_till_next_play_ms: int = 0

@export var bus: Bus
@export var streams: Array[AudioStream]

enum Bus{
	Master, Background, Music, Ambient, Phone
}

var player_instances: Array[AudioStreamPlayer]
var last_play_time_ms: int

var guid: int

func _ready():
	guid = GlobalInfo.get_guid()
