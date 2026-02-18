#class_name Events
extends Node

var global_info: GlobalInfoEvents = GlobalInfoEvents.new()
var map: MapEvents = MapEvents.new()
var energy_dashboard: EnergyDashboardEvents = EnergyDashboardEvents.new()

signal panic
signal panic_stop

class GlobalInfoEvents:
	signal energy_count_changed
	signal energy_cores_changed
	signal galaxy_changed
	signal star_changed
	signal destination_changed
	signal destination_galaxy_changed
	signal destination_star_changed

class MapEvents:
	signal ready() # called when the script is ready
	signal opened(is_opened: bool)

class EnergyDashboardEvents:
	signal launched()
	signal launch_covered_screen()
	signal launch_ended()
