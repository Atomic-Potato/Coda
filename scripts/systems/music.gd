class_name Music extends Node

@export var fade_out: float = 1
@export var ambient_music_delay_range: Vector2 = Vector2(10, 30)
@export_range(0,10) var delay_before_arrival_music:float = 3

@export_category('Tracks')
@export var ambient: Sound
@export var arrival: Sound

var current_track: Track
var _track_reserver_id: int = -1

func _ready():
	ambient_music()
	Events.energy_dashboard.launched.connect(stop_current_track)
	Events.energy_dashboard.launched.connect(func(): _track_reserver_id = arrival.guid)
	Events.energy_dashboard.launch_ended.connect(arrival_music)

func play(s: Sound)-> void:
	if _track_reserver_id == -1 or s.guid == _track_reserver_id: _track_reserver_id = -1
	else: return
	
	if not s or s.volume_db == -80: return
	if current_track: current_track.stop(fade_out)
	current_track = Track.new()
	var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	current_track.player = player
	s.player_instances.append(player)
	add_child(current_track)
	add_child(player)
	
	var randomizer: AudioStreamRandomizer = AudioStreamRandomizer.new()
	randomizer.random_pitch = s.random_pitch
	randomizer.random_volume_offset_db = s.random_volume_offset_db
	for stream: AudioStream in s.streams:
		randomizer.add_stream(0, stream)
		
	player.stream = randomizer
	player.volume_db = s.volume_db
	player.pitch_scale = s.pitch_scale
	player.bus = str(s.Bus.find_key(s.bus))
	player.play()
	await player.finished
	if player:
		s.player_instances.remove_at(s.player_instances.find(player))
		current_track.stop(100)
		current_track = null

class Track extends Node:
	var player: AudioStreamPlayer2D
	
	func stop(fade_out)-> void:
		while player.volume_db > -75:
			await get_tree().physics_frame
			player.volume_db = clampf(player.volume_db - fade_out, -80, player.volume_db)
		player.queue_free()
		queue_free()

func ambient_music():
	while true:
		if current_track and current_track.player: 
			await get_tree().physics_frame
			continue 
		await get_tree().create_timer(randf_range(ambient_music_delay_range.x, ambient_music_delay_range.y)).timeout
		if current_track and current_track.player: continue
		play(ambient)

func arrival_music():
	await  get_tree().create_timer(delay_before_arrival_music).timeout
	play(arrival)

func stop_current_track()-> void:
	if current_track:
		current_track.stop(fade_out)









#
