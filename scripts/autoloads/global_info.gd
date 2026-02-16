## class_name GlobalInfo
extends Node

const CORE_ENERGY: int = 10
const MAX_ENERGY_COUNT: int = 25

enum COST {
	SECTOR = 1,
	STAR_LAUNCH = 1,
}

var galaxy: Galaxy:
	set(v):
		galaxy = v
		Events.global_info.galaxy_changed.emit()

var star: Star:
	set(v):
		star = v
		Events.global_info.star_changed.emit()

@export var energy_count: int = 99:
	set(v):
		energy_count = v
		Events.global_info.energy_count_changed.emit()
@export var energy_cores: int = 10:
	set(v):
		energy_cores = v
		Events.global_info.energy_cores_changed.emit()
