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

@export_category('SFX: Small Puter')
@export var sfx_character_tick_main: Sound
@export var sfx_character_tick_secondary: Sound

@export_category('Devices')
@export var sfx_scope_handle_tick: Sound


@export_category('Other')
@export var sfx_switch: Sound
@export var sfx_button_high: Sound
@export var sfx_button_low: Sound

func play_sound(s: Sound, pitch_override: float = -1)-> void:
	if not s or s.volume_db == -80: return
	if s.delay_till_next_play_ms > 0:
		var ticks: int = Time.get_ticks_msec()
		if  ticks - s.last_play_time_ms < s.delay_till_next_play_ms:
			return
		else: s.last_play_time_ms = ticks 
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	s.player_instances.append(player)
	add_child(player)
	
	
	var randomizer: AudioStreamRandomizer = AudioStreamRandomizer.new()
	randomizer.random_pitch = s.random_pitch
	randomizer.random_volume_offset_db = s.random_volume_offset_db
	for stream: AudioStream in s.streams:
		randomizer.add_stream(0, stream)
	
	player.stream = randomizer
	player.volume_db = s.volume_db
	player.pitch_scale = s.pitch_scale if pitch_override <= -1 else pitch_override
	player.bus = str(s.Bus.find_key(s.bus))
	player.play()
	await player.finished
	player.queue_free()
	s.player_instances.remove_at(s.player_instances.find(player))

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
	
	Events.small_puter.character_written_main.connect(func(): play_sound(sfx_character_tick_main))
	Events.small_puter.character_written_secondary.connect(func(): play_sound(sfx_character_tick_secondary))
	
	Events.time_scope.tick_dragged.connect(func(value: float, min: float, max: float):
		play_sound(
			sfx_scope_handle_tick, 
			remap(value, min, max, sfx_scope_handle_tick.pitch_min, sfx_scope_handle_tick.pitch_max)
		)
	)















#
