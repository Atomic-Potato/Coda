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
	STAR_LAUNCH = 2,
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

var _prev_energy_count: int = -1
@export var energy_count: int:
	set(v):
		v = clamp(v, 0, MAX_ENERGY)
		if v == energy_count: return
		_prev_energy_count = energy_count
		energy_count = v
		if energy_count == 0 and is_infinite_energy: energy_count = MAX_ENERGY
		if energy_count == 0: Events.global_info.energy_depleted.emit()
		Events.global_info.energy_count_changed.emit()
var _prev_energy_cores: int = -1
@export var energy_cores: int:
	set(v):
		v = clamp(v, 0, MAX_CORES)
		if v == energy_cores: return
		_prev_energy_cores = energy_cores
		energy_cores = v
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

func has_sufficient_launch_resources()-> bool:
	var has_the_guds: bool
	if GlobalInfo.destination_galaxy:
		has_the_guds = GlobalInfo.energy_cores >= GlobalInfo.destination_galaxy.required_cores
	elif GlobalInfo.destination_star:
		has_the_guds = GlobalInfo.energy_count >= GlobalInfo.COST.STAR_LAUNCH or grace_jump == GraceJump.AVAILABLE
	return has_the_guds

## Returns true if it manages to consume a resource
func consume_launch_resources()-> bool:
	if GlobalInfo.destination_galaxy:
		GlobalInfo.energy_cores -= GlobalInfo.destination_galaxy.required_cores
		return true
	elif GlobalInfo.destination_star:
		if GlobalInfo.energy_count > 0:
			GlobalInfo.energy_count -= GlobalInfo.COST.STAR_LAUNCH
			return true
		elif grace_jump == GraceJump.AVAILABLE:
			grace_jump = GraceJump.USED
			return true
		return false
	return false

func _update_grace_jump()-> void:
	match grace_jump:
		GraceJump.USED, GraceJump.AVAILABLE:
			if energy_count != 0: 
				grace_jump = GraceJump.UNAVAILABLE
		GraceJump.UNAVAILABLE:
			if energy_count == 0: grace_jump = GraceJump.AVAILABLE
