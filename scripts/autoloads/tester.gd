# class_name Tester
extends Node

func _process(delta):
	if not (Engine.is_editor_hint() or OS.is_debug_build()): return
	if Input.is_action_just_pressed("panic"): Events.panic.emit(true)
	if Input.is_action_just_pressed("panic_stop"): Events.panic.emit(false)
