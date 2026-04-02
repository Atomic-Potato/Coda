## class_name GlobalInfo
extends Node

@export var MAX_CORES: int = 3
@export var MAX_ENERGY: int = 10

var is_infinite_energy: bool = false:
	set(v):
		is_infinite_energy = true
		energy_count = MAX_ENERGY
		
var is_infinite_cores: bool = false:
	set(v):
		is_infinite_cores = v
		energy_cores = MAX_CORES

enum COST {
	SECTOR = 1,
	STAR_LAUNCH = 0,
	SCAN_LUMIN = 0,
	SCAN_ECHO = 0,
	SCAN_TIME = 0,
}

var galaxy: Galaxy:
	set(v):
		if galaxy == v: return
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
		if star == v: return
		star = v
		Events.global_info.star_changed.emit()
var destination_star: Star:
	set(v):
		destination_star = v
		if v != null: destination_galaxy = null
		Events.global_info.destination_star_changed.emit()
		Events.global_info.destination_changed.emit()

@export var energy_count: int:
	set(v):
		energy_count = clamp(v, 0, MAX_ENERGY)
		if energy_count == 0 and is_infinite_energy: energy_count = MAX_ENERGY
		if energy_count == 0: Events.global_info.energy_depleted.emit()
		Events.global_info.energy_count_changed.emit()
@export var energy_cores: int:
	set(v):
		energy_cores = clamp(v, 0, MAX_CORES)
		if energy_cores == 0 and is_infinite_cores: energy_cores = MAX_CORES
		Events.global_info.energy_cores_changed.emit()

var grace_jump: GraceJump:
	set(v):
		if grace_jump != v:
			grace_jump = v
			Events.global_info.grace_jump_changed.emit()

var space_parent_node: Control

enum GraceJump{
	UNAVAILABLE, USED, AVAILABLE
}

func _ready():
	_ready_delayed()
	Events.global_info.energy_count_changed.connect(_update_grace_jump)
	
func _ready_delayed():
	await get_tree().create_timer(1).timeout
	energy_count = MAX_ENERGY
	energy_cores = MAX_CORES

func clear_destination()-> void:
	destination_star = null
	destination_galaxy = null
	Events.global_info.destination_cleared.emit()

var _current_guid: int = -1
func get_guid()-> int:
	_current_guid += 1
	return _current_guid

func _update_grace_jump()-> void:
	match grace_jump:
		GraceJump.USED:
			if energy_count != 0: grace_jump = GraceJump.UNAVAILABLE
		GraceJump.UNAVAILABLE:
			if energy_count == 0: grace_jump = GraceJump.AVAILABLE
		GraceJump.AVAILABLE:
			if energy_count != 0: grace_jump = GraceJump.UNAVAILABLE
