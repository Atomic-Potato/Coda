#class_name Events
extends Node

var map: MapEvents = MapEvents.new()
var energy_dashboard: EnergyDashboardEvents = EnergyDashboardEvents.new()

class MapEvents:
	signal ready() # called when the script is ready
	signal opened(is_opened: bool)
	signal selected_galaxy(galaxy: Galaxy)
	signal set_player_galaxy(galaxy: Galaxy)

class EnergyDashboardEvents:
	signal launched()
	signal launch_covered_screen()
	signal launch_ended()
