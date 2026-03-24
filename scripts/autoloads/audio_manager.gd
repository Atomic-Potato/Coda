## class_name AudioManager
extends Node


@export_category('SFX: Super Puter')
@export var sfx_cable_plug: Sound
@export var sfx_cable_unplug: Sound
@export var sfx_cable_drag_in: Sound
@export var sfx_cable_drag_out: Sound
@export var sfx_cable_drop: Sound
@export var sfx_cable_grab: Sound
@export var sfx_character_tick_device_state: Sound
@export var sfx_handle_grab: Sound
@export var sfx_handle_let_go: Sound
@export var sfx_screen_update: Sound
@export var sfx_screen_no_signal: Sound
@export var sfx_screen_humming: Sound

@export_category('SFX: Small Puter')
@export var sfx_character_tick_main: Sound
@export var sfx_character_tick_secondary: Sound

@export_category('Devices')
@export var sfx_scope_handle_tick: Sound


@export_category('Other')
@export var sfx_switch: Sound
@export var sfx_button_high: Sound
@export var sfx_button_low: Sound
@export var sfx_light_blink: Sound

## Returns a sound token to be passed for stop_sound if sound is loopable, otherwise null
func play_sound(s: Sound, pitch_override: float = -1, parent: Node2D = null)-> SoundToken:
	if not s or s.volume_db == -80: return
	if s.delay_till_next_play_ms > 0:
		var ticks: int = Time.get_ticks_msec()
		if  ticks - s.last_play_time_ms < s.delay_till_next_play_ms:
			return
		else: s.last_play_time_ms = ticks 
	var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	s.player_instances.append(player)
	if parent: parent.add_child(player)
	else: add_child(player)
	
	var randomizer: AudioStreamRandomizer = AudioStreamRandomizer.new()
	randomizer.random_pitch = s.random_pitch
	randomizer.random_volume_offset_db = s.random_volume_offset_db
	for stream: AudioStream in s.streams:
		randomizer.add_stream(0, stream)
	
	player.stream = randomizer
	player.volume_db = s.volume_db
	player.pitch_scale = s.pitch_scale if pitch_override <= -1 else pitch_override
	player.max_distance = s.max_distance
	player.bus = str(s.Bus.find_key(s.bus))
	player.play()
	
	## Return a token to be stopped later if the sound loops
	if s.is_looped: return SoundToken.new(s, player)
	
	## else free when finished
	await player.finished
	player.queue_free()
	s.player_instances.remove_at(s.player_instances.find(player))
	return null 

func stop_sound(token: SoundToken)-> void:
	if not token: 
		push_warning('Cannot stop null token')
		return
	token.stream_player.stop()
	token.sound.player_instances.remove_at(
		token.sound.player_instances.find(token.stream_player))
	token.stream_player.queue_free()

class SoundToken:
	var sound: Sound
	var stream_player: AudioStreamPlayer2D
	func _init(sound: Sound, player: AudioStreamPlayer2D):
		self.sound = sound
		stream_player = player

var _token_screen_no_signal: SoundToken
var _token_screen_humming: SoundToken
func _ready():
	Events.button_changed_state.connect(func(high: bool): 
		if high: play_sound(sfx_button_high)
		else: play_sound(sfx_button_low))
	Events.switch_changed_state.connect(func(): play_sound(sfx_switch))
	
	Events.map.cable_plugged.connect(func(): play_sound(sfx_cable_plug))
	Events.map.cable_unplugged.connect(func(): play_sound(sfx_cable_unplug))
	Events.map.cable_drag_in.connect(func(): play_sound(sfx_cable_drag_in))
	Events.map.cable_drag_out.connect(func(): play_sound(sfx_cable_drag_out))
	Events.map.cable_grab.connect(func(): play_sound(sfx_cable_grab))
	Events.map.cable_drop.connect(func(): play_sound(sfx_cable_drop))
	Events.map.device_state_character_written.connect(func(): play_sound(sfx_character_tick_device_state))
	Events.map.handle_grab.connect(func(): play_sound(sfx_handle_grab))
	Events.map.handle_let_go.connect(func(): play_sound(sfx_handle_let_go))
	Events.map.updated_screen_animtion_played.connect(func(): play_sound(sfx_screen_update))
	Events.map.no_signal_screen_start.connect(func(source: Node2D): 
		_token_screen_no_signal = await play_sound(sfx_screen_no_signal, -1, source)
		stop_sound(_token_screen_humming)
	)
	Events.map.no_signal_screen_end.connect(func(source: Node2D): 
		stop_sound(_token_screen_no_signal)
		_token_screen_humming = await play_sound(sfx_screen_humming, -1, source)
	)
	
	Events.light_blink.connect(func(): play_sound(sfx_light_blink))
	Events.small_puter.character_written_main.connect(func(): play_sound(sfx_character_tick_main))
	Events.small_puter.character_written_secondary.connect(func(): play_sound(sfx_character_tick_secondary))
	Events.time_scope.tick_dragged.connect(func(value: float, min: float, max: float):
		play_sound(
			sfx_scope_handle_tick, 
			remap(value, min, max, sfx_scope_handle_tick.pitch_min, sfx_scope_handle_tick.pitch_max)
		)
	)















#
