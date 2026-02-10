class_name EnergyDashboard extends Node

const ANIM_EFFECT_LAUNCH: StringName = 'effect_launch'

@export_category("Components")
@export var _anim_player: AnimationPlayer
@export var _label_energy: Label
@export var _label_cores: Label
@export var _button_launch: Button

var _destination_galaxy: Galaxy

func _ready():
	_update_label_cores()
	_update_label_energy()
	_update_launch_button()
	Events.global_info.energy_cores_changed.connect(_update_launch_button)
	Events.global_info.energy_cores_changed.connect(_update_label_cores)
	Events.global_info.energy_count_changed.connect(_update_label_energy)
	_button_launch.pressed.connect(_launch)
	Events.map.selected_galaxy.connect(_on_events_map_selected_galaxy)

func _launch()-> void:
	if _is_can_launch():
		GlobalInfo.energy_cores -= _destination_galaxy.required_cores
		_anim_player.play(ANIM_EFFECT_LAUNCH)
		_update_launch_button()
		Events.energy_dashboard.launched.emit()

func _on_events_map_selected_galaxy(galaxy: Galaxy)-> void:
	_destination_galaxy = galaxy
	_update_launch_button()

func _update_launch_button()->void:
	if _is_can_launch(): _button_launch.show()
	else: _button_launch.hide()
func _update_label_energy()->void:
	_label_energy.text = str(GlobalInfo.energy_count)
func _update_label_cores()->void:
	_label_cores.text = str(GlobalInfo.energy_cores)

func _is_can_launch()-> bool:
	return \
		_destination_galaxy \
		and GlobalInfo.energy_cores >= _destination_galaxy.required_cores \
		and not _anim_player.current_animation == ANIM_EFFECT_LAUNCH

func _emit_launch_covered_screen()-> void:
	Events.energy_dashboard.launch_covered_screen.emit()

func _emit_launch_ended()-> void:
	Events.energy_dashboard.launch_ended.emit()
