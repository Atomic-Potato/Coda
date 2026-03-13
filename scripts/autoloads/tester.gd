# class_name Tester
extends Node

func _ready():
	DirAccess.make_dir_absolute("user://Screenshots")

func _process(_delta):
	if not (Engine.is_editor_hint() or OS.is_debug_build()): return
	if Input.is_action_just_pressed("panic"): Events.panic.emit(true)
	if Input.is_action_just_pressed("panic_stop"): Events.panic.emit(false)
	if Input.is_action_just_pressed("screenshot"): screenshot()
	
	if Input.is_action_pressed("modifier"): 
		if Input.is_action_just_pressed("add"): GlobalInfo.energy_cores += 1
		if Input.is_action_just_pressed("remove"): GlobalInfo.energy_cores -= 1
	else:
		if Input.is_action_just_pressed("add"): GlobalInfo.energy_count += 1
		if Input.is_action_just_pressed("remove"): GlobalInfo.energy_count -= 1
func screenshot()-> void:
	var i: int = 0
	while true:
		var file_name: String = ProjectSettings.globalize_path(
			"user://Screenshots/TheAfterLight_" + str(i) + ".png")
		if FileAccess.file_exists(file_name):
			i += 1
			continue
		get_viewport().get_texture().get_image().save_png(file_name)
		print("Screenshot captured. " + file_name)
		break
