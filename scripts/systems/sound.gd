class_name Sound extends Node

@export var bus: Bus
@export var streams: Array[AudioStream]

enum Bus{
	Master, Background, Music, Ambient, Phone
}
