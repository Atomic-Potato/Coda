class_name EnergyDashboard extends Node

const ANIM_LAUNCH_START: StringName = 'launch_start'
const ANIM_LAUNCH_START_TRANSITION: StringName = 'launch_start_transition'
const ANIM_LAUNCH_LOOP: StringName = 'launch_loop'
const ANIM_LAUNCH_END: StringName = 'launch_end'
const ANIM_LEVER_READY: StringName = 'ready'
const ANIM_LEVER_LAUNCH: StringName = 'launch'
const ANIM_LEVER_FAIL: StringName = 'fail'

@export var _bars_fillup_speed_multiplier: float = 2
## How many times the launch animation loops before arriving to destination
@export var _launch_animation_loops: int = 4
@export_category("Components")
@export var _anim_player: AnimationPlayer
@export var _lever_animator: AnimationPlayer
@export var _cores_container: Control
@export var _cores_fill_up_bar: ColorRect
@export var _energy_container: Control
@export var _energy_fill_up_bar: ColorRect
@export var _tick: PackedScene
@export var _launch_handle: Handle
@export var _launch_light: Light

@export_category('**DEPRECTAED**')
@export var _button_launch: Button

var _cores_ticks: Array[Tick]
var _energy_ticks: Array[Tick]

func _ready():
	_update_displayed_cores()
	_update_displayed_energy()
	_update_launch_button()
	
	Events.global_info.energy_cores_changed.connect(_update_launch_button)
	Events.global_info.energy_cores_changed.connect(_update_displayed_cores)
	Events.global_info.energy_count_changed.connect(_update_displayed_energy)
	_launch_handle.pulled.connect(_launch)
	Events.global_info.destination_changed.connect(_update_launch_button)

func _launch()-> void:
	if _is_can_launch():
		if GlobalInfo.destination_galaxy:
			GlobalInfo.energy_cores -= GlobalInfo.destination_galaxy.required_cores
		elif GlobalInfo.destination_star:
			GlobalInfo.energy_count -= GlobalInfo.COST.STAR_LAUNCH
		_play_launch_animation()
		_update_launch_button()
		Events.energy_dashboard.launched.emit()
		
		_lever_animator.play(ANIM_LEVER_LAUNCH)
		await Events.energy_dashboard.launch_ended
		_lever_animator.play('RESET')
	else:
		_lever_animator.play(ANIM_LEVER_FAIL, -1, 0.75)

func _play_launch_animation()-> void:
	_anim_player.play(ANIM_LAUNCH_START, -1, 3)
	await _anim_player.animation_finished
	_anim_player.play(ANIM_LAUNCH_START_TRANSITION)
	await _anim_player.animation_finished
	Events.energy_dashboard.launch_covered_screen.emit()
	for i in range(_launch_animation_loops):
		_anim_player.play(ANIM_LAUNCH_LOOP)
		await _anim_player.animation_finished
	_anim_player.play(ANIM_LAUNCH_END)
	await _anim_player.animation_finished
	Events.energy_dashboard.launch_ended.emit()
	

func _update_launch_button()->void:
	if _is_can_launch(): 
		_lever_animator.play(ANIM_LEVER_READY)
	else: 
		_lever_animator.play('RESET')


func _is_can_launch()-> bool:
	var is_sufficient_energy: bool
	if GlobalInfo.destination_galaxy:
		is_sufficient_energy = GlobalInfo.energy_cores >= GlobalInfo.destination_galaxy.required_cores
	elif GlobalInfo.destination_star:
		is_sufficient_energy = GlobalInfo.energy_count >= GlobalInfo.COST.STAR_LAUNCH
	
	return is_sufficient_energy and not _anim_player.is_playing()


var _energy_bar_token: Funky.CancellationToken
var _energy_target: BarTarget = BarTarget.new()
func _update_displayed_energy()->void:
	var energy_size: float = _energy_container.size.x / GlobalInfo.MAX_ENERGY
	_energy_target.target = energy_size * GlobalInfo.energy_count
	
	if not _energy_bar_token or _energy_bar_token.is_job_done:
		_energy_bar_token = Funky.CancellationToken.new()
		_update_bar(
			_energy_fill_up_bar, 
			_energy_target,
			_energy_container, 
			_energy_bar_token
		)
	_update_bar_ticks(
		GlobalInfo.energy_count,
		energy_size,
		_energy_ticks,
		_energy_container,
		_energy_bar_token
	)

var _core_bar_token: Funky.CancellationToken
var _core_target: BarTarget = BarTarget.new()
func _update_displayed_cores()->void:
	# managing bar
	var core_size: float = _cores_container.size.x / GlobalInfo.MAX_CORES
	_core_target.target = core_size * GlobalInfo.energy_cores
	if not _core_bar_token or _core_bar_token.is_job_done:
		_core_bar_token = Funky.CancellationToken.new()
		_update_bar(
			_cores_fill_up_bar, 
			_core_target,
			_cores_container, 
			_core_bar_token
		)
	_update_bar_ticks(
		GlobalInfo.energy_cores,
		core_size,
		_cores_ticks,
		_cores_container,
		_core_bar_token
	)
	
class BarTarget:
	var target: float
## i really hope i dont have to work on this function again
func _update_bar(bar: ColorRect, bt: BarTarget, bg_node: Control, cancel_token: Funky.CancellationToken)-> void:
	var is_increasing: bool = bt.target > bar.size.x
	var prev_target: float = bt.target
	
	var sub_bar: Tick = _tick.instantiate()
	sub_bar.animate_on_ready = false
	sub_bar.scale.x = 0
	bg_node.add_child(sub_bar)
	bg_node.move_child(sub_bar, 0)
	
	var t: float = 0
	var last_frame_time: float = (Time.get_ticks_msec() / 1000.0)
	var initial_value: float
	
	if is_increasing:
		sub_bar.position.x = bar.size.x
		initial_value = 1
		while t <= 1:
			var scale_target: float = bt.target - bar.size.x
			if cancel_token and cancel_token.is_canceled: 
				sub_bar.queue_free()
				return
				
			if prev_target != scale_target:
				t = 0
				initial_value = sub_bar.scale.x
				prev_target = scale_target
			
			var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
			t += delta * _bars_fillup_speed_multiplier
			last_frame_time = Time.get_ticks_msec() / 1000.0
			
			sub_bar.scale.x = lerpf(initial_value, scale_target, t)
			await get_tree().process_frame
		t = 0
		last_frame_time = (Time.get_ticks_msec() / 1000.0)
	
	while not cancel_token.is_job_done:
		initial_value = bar.size.x
		var scale_initial: float = initial_value + sub_bar.scale.x
		while t <= 1 and bar.size.x != bt.target:
			if cancel_token and cancel_token.is_canceled: 
				sub_bar.queue_free()
				return
			
			if not is_increasing:
				sub_bar.position.x = bar.size.x - 2
				sub_bar.scale.x = scale_initial - bar.size.x + 2
			
			if prev_target != bt.target:
				t = 0
				initial_value = bar.size.x
				prev_target = bt.target
			
			var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
			t += delta * _bars_fillup_speed_multiplier * 1.5
			last_frame_time = Time.get_ticks_msec() / 1000.0
			
			bar.size.x = lerpf(initial_value, bt.target, t)
			if bt.target < initial_value:
				bar.size.x = clamp(bar.size.x, bt.target, initial_value)
			else:
				bar.size.x = clamp(bar.size.x, initial_value, bt.target)
			await get_tree().process_frame
		
		if not is_increasing:
			t = 0
			last_frame_time = (Time.get_ticks_msec() / 1000.0)
			initial_value = sub_bar.scale.x
			while t <= 1 and sub_bar.scale.x > 0.1:
				if cancel_token and cancel_token.is_canceled: 
					sub_bar.queue_free()
					return
				
				if prev_target != bt.target:
					break
				
				var delta: float = (Time.get_ticks_msec() / 1000.0) - last_frame_time
				t += delta * _bars_fillup_speed_multiplier
				last_frame_time = Time.get_ticks_msec() / 1000.0
				
				sub_bar.scale.x = lerpf(initial_value, 0, t)
				await get_tree().process_frame
			if prev_target != bt.target: 
				continue
		sub_bar.queue_free()
		if cancel_token:  cancel_token.is_job_done = true

func _update_bar_ticks(count: int, size: float, ticks: Array[Tick], container: Control, cancel_token: Funky.CancellationToken):
	if count < ticks.size():
		var arr_size: int = ticks.size()
		for i in range(count, arr_size):
			if cancel_token.is_canceled: return
			if not ticks.is_empty() and i < ticks.size():
				if ticks[i]: 
					await ticks[i].obliterate()
				ticks.remove_at(i)
	else:
		for i in range(ticks.size() + 1, count):
			if cancel_token.is_canceled: return 
			var tick: Tick = _tick.instantiate()
			tick.position.x = i * size
			container.add_child(tick)
			tick.move_to_front()
			ticks.append(tick)
			await tick.instantiated
