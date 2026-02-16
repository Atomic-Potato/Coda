class_name EnergyDashboard extends Node

const ANIM_EFFECT_LAUNCH: StringName = 'effect_launch'

@export_category("Components")
@export var _anim_player: AnimationPlayer
@export var _label_energy: Label
@export var _label_cores: Label
@export var _button_launch: Button

var _destination_galaxy: Galaxy
var _destination_star: Star

func _ready():
	_update_label_cores()
	_update_label_energy()
	_update_launch_button()
	
	Events.global_info.energy_cores_changed.connect(_update_launch_button)
	Events.global_info.energy_cores_changed.connect(_update_label_cores)
	Events.global_info.energy_count_changed.connect(_update_label_energy)
	
	_button_launch.pressed.connect(_launch)
	
	Events.map.selected_galaxy.connect(_on_events_map_selected_galaxy)
	Events.map.selected_star.connect(_on_events_map_selected_star)
	
	Events.energy_dashboard.launch_ended.connect(_reset_destinations)

func _launch()-> void:
	if _is_can_launch():
		print("TODO: Different anims for galaxy and star launches")
		if _destination_galaxy:
			GlobalInfo.energy_cores -= _destination_galaxy.required_cores
		elif _destination_star:
			GlobalInfo.energy_count -= GlobalInfo.COST.STAR_LAUNCH
		_anim_player.play(ANIM_EFFECT_LAUNCH)
		_update_launch_button()
		Events.energy_dashboard.launched.emit()

func _on_events_map_selected_galaxy(galaxy: Galaxy)-> void:
	_destination_galaxy = galaxy
	_destination_star = null
	_update_launch_button()

func _on_events_map_selected_star(star: Star)-> void:
	_destination_galaxy = null
	_destination_star = star
	_update_launch_button()

func _update_launch_button()->void:
	if _is_can_launch(): _button_launch.show()
	else: _button_launch.hide()
func _update_label_energy()->void:
	_label_energy.text = str(GlobalInfo.energy_count)
func _update_label_cores()->void:
	_label_cores.text = str(GlobalInfo.energy_cores)

func _is_can_launch()-> bool:
	var is_sufficient_energy: bool
	if _destination_galaxy:
		is_sufficient_energy = GlobalInfo.energy_cores >= _destination_galaxy.required_cores
	elif _destination_star:
		is_sufficient_energy = GlobalInfo.energy_count >= GlobalInfo.COST.STAR_LAUNCH
	
	return is_sufficient_energy and not _anim_player.is_playing()

func _reset_destinations()-> void:
	_destination_galaxy = null
	_destination_star = null

func _emit_launch_covered_screen()-> void:
	Events.energy_dashboard.launch_covered_screen.emit()
	if _destination_galaxy: Events.energy_dashboard.launch_covered_screen_galaxy.emit()
	elif _destination_star: Events.energy_dashboard.launch_covered_screen_star.emit()
	
func _emit_launch_ended()-> void:
	Events.energy_dashboard.launch_ended.emit()
	if _destination_galaxy: Events.energy_dashboard.launch_ended_galaxy.emit()
	elif _destination_star: Events.energy_dashboard.launch_ended_star.emit()
