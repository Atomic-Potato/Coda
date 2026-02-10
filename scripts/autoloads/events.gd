#class_name Events
extends Node

var global_info: GlobalInfoEvents = GlobalInfoEvents.new()
var map: MapEvents = MapEvents.new()
var energy_dashboard: EnergyDashboardEvents = EnergyDashboardEvents.new()

class GlobalInfoEvents:
	signal energy_count_changed
	signal energy_cores_changed
	signal galaxy_changed

class MapEvents:
	signal ready() # called when the script is ready
	signal opened(is_opened: bool)
	signal selected_galaxy(galaxy: Galaxy)
	signal set_player_galaxy(galaxy: Galaxy)

class EnergyDashboardEvents:
	signal launched()
	signal launch_covered_screen()
	signal launch_ended()
