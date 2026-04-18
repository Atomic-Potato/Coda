class_name GameManager extends Node

@export_category('Random Stars')
@export var _random_star_template: Star
@export_range(0, 4, 1) 
var _random_stars_lumin_range: int = 1
@export_range(0, 100, 1) 
var _random_stars_amplitude_range: int = 100
@export_range(0, 100, 1) 
var _random_stars_frequency_range: int = 100

var main_scene: PackedScene

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
	Events.global_info.star_changed.connect(_on_star_changed)
	Events.global_info.star_changed.connect(_run_star_entry_sequence)
	Events.global_info.galaxy_changed.connect(_run_galaxy_entry_sequence)
	
func _check_for_game_loss()-> void:
	if not ctxt.global_info.has_sufficient_launch_resources():
		Events.game_manager.game_lost.emit()
		restart_game()

func restart_game()-> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().reload_current_scene()

func forge_random_star_object()-> Star:
	var star: Star = _random_star_template.duplicate(true)
	star.type = Star.Type.OBJECT
	star.name = char(randi_range(65, 90)) + '-'
	star.name += str(randi_range(100, 999))
	star.lumin = randi_range(0, _random_stars_lumin_range)
	star.amplitude = randi_range(20, _random_stars_amplitude_range)
	star.frequency = randi_range(0, _random_stars_frequency_range)
	return star

func instantiate(scene: PackedScene)-> Node:
	var node: Node = scene.instantiate()
	if node.has_method("initialize"):
		node.initialize(ctxt)
	return node

func _run_star_entry_sequence()-> void:
	if ctxt.global_info.star: 
		ctxt.global_info.star.entry_sequence.start()
func _run_galaxy_entry_sequence()-> void:
	if ctxt.global_info.galaxy: ctxt.global_info.galaxy.entry_sequence.start()

func _on_star_changed()-> void:
	ctxt.global_info.star.entry_sequence.finished.connect(_check_for_game_loss)
