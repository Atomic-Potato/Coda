## class_name GlobalInfo
extends Node

const CORE_ENERGY: int = 10
const MAX_ENERGY_COUNT: int = 25

enum COST {
	SECTOR = 1,
	STAR_LAUNCH = 1,
	SCAN_LUMIN = 1,
	SCAN_ECHO = 1,
	SCAN_TIME = 1,
}

var galaxy: Galaxy:
	set(v):
		galaxy = v
		Events.global_info.galaxy_changed.emit()
var destination_galaxy: Galaxy:
	set(v):
		destination_galaxy = v
		if v != null: destination_star = null
		Events.global_info.destination_galaxy_changed.emit()
		Events.global_info.destination_changed.emit()
		
var star: Star:
	set(v):
		star = v
		Events.global_info.star_changed.emit()
var destination_star: Star:
	set(v):
		destination_star = v
		if v != null: destination_galaxy = null
		Events.global_info.destination_star_changed.emit()
		Events.global_info.destination_changed.emit()

@export var energy_count: int = 99:
	set(v):
		energy_count = v
		Events.global_info.energy_count_changed.emit()
@export var energy_cores: int = 10:
	set(v):
		energy_cores = v
		Events.global_info.energy_cores_changed.emit()

func clear_destination()-> void:
	destination_star = null
	destination_galaxy = null
