class_name Sequence extends Node

@export var is_always_restart: bool

signal finished
var sequence_objects: Array[SequenceObject]
var _sequence_index: int = 0
var _cancel_token: Funky.CancellationToken

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
	for object in get_children():
		if object is SequenceObject: 
			sequence_objects.append(object)
			if object.has_method('initialize'): 
				object.initialize(ctxt)
	#print('Loaded actions: ', sequence_objects.size())

func start(restart: bool = false, cancel_token: Funky.CancellationToken = null)-> void:
	if sequence_objects.is_empty(): 
		finished.emit()
		#push_warning('Empty sequence: ', name)
		return
	_cancel_token = cancel_token if cancel_token else Funky.CancellationToken.new()
	if is_always_restart or restart: _restart()
	while not is_finished():
		await sequence_objects[_sequence_index].run(_cancel_token)
		_sequence_index += 1
	finished.emit()

func stop()-> void:
	if _cancel_token: _cancel_token.is_canceled = true

func is_finished()-> bool:
	return _sequence_index >= sequence_objects.size()

func _restart():
	_sequence_index = -1
	stop()
	_cancel_token = Funky.CancellationToken.new()
