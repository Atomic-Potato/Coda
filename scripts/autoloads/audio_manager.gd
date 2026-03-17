## class_name AudioManager
extends Node

@export_category('SFX: Super Puter')
@export var sfx_cable_plug: Sound
@export var sfx_cable_unplug: Sound

func play_sound(s: Sound)-> void:
	var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	add_child(player)
	player.stream = s.streams[0]
	player.bus = str(s.Bus.get(s.bus))
	player.play()
	await player.finished
	player.queue_free()

func _ready():
	Events.map.cable_plugged.connect(func(): play_sound(sfx_cable_plug))
	Events.map.cable_unplugged.connect(func(): play_sound(sfx_cable_unplug))
