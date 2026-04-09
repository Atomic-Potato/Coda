class_name Tester extends Node

@export var _debugging_label: Label
@export var _mr_potato: PackedScene

func _ready():
	if not (Engine.is_editor_hint() or OS.is_debug_build()): return
	DirAccess.make_dir_absolute("user://Screenshots")
	write('Press H for list of hax')
	call_deferred('_ready_deferred')
	
func _ready_deferred()-> void:
	get_tree().root.move_child(self, get_tree().root.get_child_count() - 1)
	
	
func _process(_delta):
	if not (Engine.is_editor_hint() or OS.is_debug_build()): return
	if Input.is_action_just_pressed("panic"): Events.panic.emit(true)
	if Input.is_action_just_pressed("panic_stop"): Events.panic.emit(false)
	if Input.is_action_just_pressed("screenshot"): 
		write('Capture: ' + screenshot())
	if Input.is_action_just_pressed('dev_spawn_mrpotato'):
		var potato: Node2D = _mr_potato.instantiate()
		ctxt.global_info.space_parent_node.add_child(potato)
	
	if Input.is_action_just_pressed('hax'):
		write(_get_all_inputs())
	
	if Input.is_action_just_pressed("dev_reload_current_scene"):
		get_tree().reload_current_scene()
	
	if Input.is_action_pressed("modifier"): 
		if Input.is_action_just_pressed("add"): ctxt.global_info.energy_cores += 1
		if Input.is_action_just_pressed("remove"): ctxt.global_info.energy_cores -= 1
		if Input.is_action_just_pressed('toggle_inf_resources'):
			ctxt.global_info.is_infinite_cores = not ctxt.global_info.is_infinite_cores
			write('Infinite cores: ' + str(ctxt.global_info.is_infinite_cores))
	else:
		if Input.is_action_just_pressed("add"): ctxt.global_info.energy_count += 1
		if Input.is_action_just_pressed("remove"): ctxt.global_info.energy_count -= 1
		if Input.is_action_just_pressed('toggle_inf_resources'):
			ctxt.global_info.is_infinite_energy = not ctxt.global_info.is_infinite_energy
			write('Infinite energy: ' + str(ctxt.global_info.is_infinite_energy))
		if Input.is_action_just_pressed("dev_music"):
			var music: int = AudioServer.get_bus_index("Music")
			AudioServer.set_bus_mute(music, not AudioServer.is_bus_mute(music))
			write("mute music: " + str(AudioServer.is_bus_mute(music)))

## Returns path
func screenshot()-> String:
	var i: int = 0
	while true:
		var file_name: String = ProjectSettings.globalize_path(
			"user://Screenshots/TheAfterLight_" + str(i) + ".png")
		if FileAccess.file_exists(file_name):
			i += 1
			continue
		get_viewport().get_texture().get_image().save_png(file_name)
		print("Screenshot captured. " + file_name)
		return file_name
	return 'failed'

var _token: Funky.CancellationToken
func write(txt: String)-> void:
	if _token:  _token.is_canceled = true
	_token = Funky.CancellationToken.new()
	_write_helper(txt, _token)
	
func _write_helper(txt: String, token: Funky.CancellationToken)-> void:
	if not (Engine.is_editor_hint() or OS.is_debug_build()): return
	_debugging_label.show()
	_debugging_label.text = txt
	_debugging_label.modulate.a = 1
	await get_tree().create_timer(3).timeout
	if token.is_canceled: return
	while _debugging_label.modulate.a > 0:
		if token.is_canceled: 
			_debugging_label.modulate.a = 1
			return
		_debugging_label.modulate.a = clamp(
			_debugging_label.modulate.a - 0.01, 0, 1)
		await get_tree().physics_frame
	_debugging_label.hide()

func _get_all_inputs()-> String:
	var out: String
	for action: String in InputMap.get_actions():
		if action.begins_with('ui'): continue
		out += action + ': '
		for event: InputEvent in InputMap.action_get_events(action):
			out += event.as_text() + ' '
		out += '\n'
	return out
	
var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
