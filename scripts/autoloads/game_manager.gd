## class_name GameManager
extends Node

@export_category('Random Stars')
@export var _random_star_template: Star
@export_range(0, 4, 1) 
var _random_stars_lumin_range: int = 1
@export_range(0, 100, 1) 
var _random_stars_amplitude_range: int = 100
@export_range(0, 100, 1) 
var _random_stars_frequency_range: int = 100

func _ready():
	Events.global_info.grace_jump_changed.connect(_check_for_game_loss)
	Events.global_info.star_changed.connect(_run_star_entry_sequence)
	Events.global_info.galaxy_changed.connect(_run_galaxy_entry_sequence)

func _check_for_game_loss()-> void:
	if GlobalInfo.grace_jump == GlobalInfo.GraceJump.USED and GlobalInfo.energy_count == 0:
		Events.game_manager.game_lost.emit()

func forge_random_star_object()-> Star:
	var star: Star = _random_star_template.duplicate(true)
	star.type = Star.Type.OBJECT
	star.name = char(randi_range(65, 90)) + '-'
	star.name += str(randi_range(100, 999))
	star.lumin = randi_range(0, _random_stars_lumin_range)
	star.amplitude = randi_range(20, _random_stars_amplitude_range)
	star.frequency = randi_range(0, _random_stars_frequency_range)
	return star

func _run_star_entry_sequence()-> void:
	if GlobalInfo.star: 
		GlobalInfo.star.entry_sequence.start()
func _run_galaxy_entry_sequence()-> void:
	if GlobalInfo.galaxy: GlobalInfo.galaxy.entry_sequence.start()










#
