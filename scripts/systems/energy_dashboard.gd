class_name EnergyDashboard extends Node

const ANIM_EFFECT_LAUNCH: StringName = 'effect_launch'

@export var _bars_fillup_speed_multiplier: float = 2

@export_category("Components")
@export var _anim_player: AnimationPlayer
@export var _cores_container: Control
@export var _cores_fill_up_bar: ColorRect
@export var _energy_container: Control
@export var _energy_fill_up_bar: ColorRect
@export var _tick: PackedScene

@export_category('**DEPRECTAED**')
@export var _button_launch: Button
@export var _label_energy: Label
@export var _label_cores: Label

var _cores_ticks: Array[Control]
var _energy_ticks: Array[Control]

func _ready():
	_update_displayed_cores()
	_update_displayed_energy()
	_update_launch_button()
	
	Events.global_info.energy_cores_changed.connect(_update_launch_button)
	Events.global_info.energy_cores_changed.connect(_update_displayed_cores)
	Events.global_info.energy_count_changed.connect(_update_displayed_energy)
	_button_launch.pressed.connect(_launch)
	Events.global_info.destination_changed.connect(_update_launch_button)

func _launch()-> void:
	if _is_can_launch():
		print("TODO: Different anims for galaxy and star launches")
		if GlobalInfo.destination_galaxy:
			GlobalInfo.energy_cores -= GlobalInfo.destination_galaxy.required_cores
		elif GlobalInfo.destination_star:
			GlobalInfo.energy_count -= GlobalInfo.COST.STAR_LAUNCH
		_anim_player.play(ANIM_EFFECT_LAUNCH)
		_update_launch_button()
		Events.energy_dashboard.launched.emit()

func _update_launch_button()->void:
	if _is_can_launch(): _button_launch.show()
	else: _button_launch.hide()

var _energy_info: BarUpdateInfo = BarUpdateInfo.new()
func _update_displayed_energy()->void:
	_label_energy.text = str(GlobalInfo.energy_count)
	var energy_size: float = _energy_container.size.x / GlobalInfo.MAX_ENERGY
	_energy_info.bar = _energy_fill_up_bar
	_energy_info.target = energy_size * GlobalInfo.energy_count
	_energy_info.bg_node = _energy_container
	_update_bar(_energy_info)
	_update_bar_ticks(
		GlobalInfo.energy_count,
		energy_size,
		_energy_ticks,
		_energy_container
	)

var _cores_info: BarUpdateInfo = BarUpdateInfo.new()
func _update_displayed_cores()->void:
	_label_cores.text = str(GlobalInfo.energy_cores)
	# managing bar
	var core_size: float = _cores_container.size.x / GlobalInfo.MAX_CORES
	_cores_info.bar = _cores_fill_up_bar
	_cores_info.target = core_size * GlobalInfo.energy_cores
	_cores_info.bg_node = _cores_container
	_update_bar(_cores_info)

	_update_bar_ticks(
		GlobalInfo.energy_cores,
		core_size,
		_cores_ticks,
		_cores_container
	)
	

class BarUpdateInfo:
	var bar: ColorRect
	var target: float
	var bg_node: Control
	var cancel_token: Funky.CancellationToken
	
func _update_bar(info: BarUpdateInfo)-> void:
	var is_increasing: bool = info.target > info.bar.size.x
	
	var sub_bar: Control = _tick.instantiate()
	info.bg_node.add_child(sub_bar)
	info.bg_node.move_child(sub_bar, 0)
	
	var t: float = 0
	var last_frame_time: float = (Time.get_ticks_msec() / 1000.0)
	var initial_value: float = info.bar.size.x
	
	if is_increasing:
		sub_bar.position.x = info.bar.size.x
		var scale_target: float = info.target - info.bar.size.x
		while t <= 1:
			if info.cancel_token and info.cancel_token.is_canceled: 
				sub_bar.queue_free()
				return
			
			var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
			t += delta * _bars_fillup_speed_multiplier
			last_frame_time = Time.get_ticks_msec() / 1000.0
			sub_bar.scale.x = lerpf(1, scale_target, t)
			sub_bar.scale.x = clamp(sub_bar.scale.x, 1, scale_target)
			await get_tree().process_frame
		t = 0
		last_frame_time = (Time.get_ticks_msec() / 1000.0)
	else:
		sub_bar.position.x = info.target
		sub_bar.scale.x = info.bar.size.x - info.target
		
	while t <= 1:
		if info.cancel_token and info.cancel_token.is_canceled: 
			sub_bar.queue_free()
			return
		
		var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
		t += delta * _bars_fillup_speed_multiplier * 1.5
		last_frame_time = Time.get_ticks_msec() / 1000.0
		
		info.bar.size.x = lerpf(initial_value, info.target, t)
		if info.target < initial_value:
			info.bar.size.x = clamp(info.bar.size.x, info.target, info.initial_value)
		else:
			info.bar.size.x = clamp(info.bar.size.x, initial_value, info.target)
		await get_tree().process_frame
	
	if not is_increasing:
		t = 0
		last_frame_time = (Time.get_ticks_msec() / 1000.0)
		initial_value = sub_bar.scale.x
		while t <= 1:
			if info.cancel_token and info.cancel_token.is_canceled: 
				sub_bar.queue_free()
				return
			
			var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
			t += delta * _bars_fillup_speed_multiplier
			last_frame_time = Time.get_ticks_msec() / 1000.0
			
			sub_bar.scale.x = lerpf(initial_value, 0, t)
			await get_tree().process_frame
	sub_bar.queue_free()
	if info.cancel_token: info.cancel_token.is_job_done = true

func _update_bar_ticks(count: int, size: float, ticks: Array[Control], container: Control):
	for tick: Control in ticks: 
		tick.queue_free()
	ticks.clear()
	for i in range(1, count):
		var tick: Control = _tick.instantiate()
		tick.position.x = i * size
		container.add_child(tick)
		tick.move_to_front()
		ticks.append(tick)

func _is_can_launch()-> bool:
	var is_sufficient_energy: bool
	if GlobalInfo.destination_galaxy:
		is_sufficient_energy = GlobalInfo.energy_cores >= GlobalInfo.destination_galaxy.required_cores
	elif GlobalInfo.destination_star:
		is_sufficient_energy = GlobalInfo.energy_count >= GlobalInfo.COST.STAR_LAUNCH
	
	return is_sufficient_energy and not _anim_player.is_playing()

func _emit_launch_covered_screen()-> void:
	Events.energy_dashboard.launch_covered_screen.emit()
	
func _emit_launch_ended()-> void:
	Events.energy_dashboard.launch_ended.emit()


	
