#class_name Events
extends Node

var game_manager: GameManagerEvents = GameManagerEvents.new()
var global_info: GlobalInfoEvents = GlobalInfoEvents.new()
var sound: SoundEvents = SoundEvents.new()
var map: MapEvents = MapEvents.new()
var small_puter: SmallPuterEvents = SmallPuterEvents.new()
var energy_dashboard: EnergyDashboardEvents = EnergyDashboardEvents.new()
var time_scope: TimeScopeEvents = TimeScopeEvents.new()
var landline: LandLineEvents = LandLineEvents.new()

signal panic(toggled_on: bool)

signal button_changed_state(high: bool)
signal switch_changed_state
signal light_blink

class GameManagerEvents:
	signal game_lost

class GlobalInfoEvents:
	signal energy_count_changed
	signal energy_cores_changed
	signal grace_jump_changed
	signal energy_depleted
	signal galaxy_changed
	signal star_changed
	signal destination_changed
	signal destination_galaxy_changed
	signal destination_star_changed
	signal destination_cleared

class MapEvents:
	signal ready() # called when the script is ready duh
	signal opened(is_opened: bool)
	signal revealed_sector(normalized_stars_positions: Array[Vector2])
	signal tab_changed(tab: Tab, previous_tab: Tab)
	signal star_selected(star: Star, normalized_position: Vector2)
	signal updated_screen ## NOTE: this and the one below should be the same but am dum dum
	signal updated_screen_animtion_played ## NOTE: im mainly using this to play the animation audio
	
	signal cable_plugged
	signal cable_unplugged
	signal cable_drag_out
	signal cable_drag_in
	signal cable_drop
	signal cable_grab
	
	signal device_state_character_written
	signal handle_grab
	signal handle_let_go
	
	signal no_signal_screen_start(source: Node2D) # am cheating i know shut up
	signal no_signal_screen_end(source: Node2D)
	
	signal moving_puter(speed: float, speed_last_frame: float)
	
	signal hovered_over_sector
	signal sector_revealed(sector: Sector) # i just realized theres another one just like this..
	signal sector_toggle_disabled(toggle_on: bool, sector: Sector)

class TimeScopeEvents:
	signal tick_dragged(value: float, min: float, max: float)

class LandLineEvents:
	signal called_number(number: int)

class EnergyDashboardEvents:
	signal launched()
	signal launch_covered_screen()
	signal launch_ended()

class SmallPuterEvents:
	signal character_written_main
	signal character_written_secondary
	signal character_written_center

## Use these when u just wish to emit a sound without having to put it in the audio manager
class SoundEvents:
	signal tick
