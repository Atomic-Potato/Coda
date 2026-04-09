class_name SequenceObject extends Node

## Use this token to stop the execution when the sequence is stopped
var _cancel_token: Funky.CancellationToken
# Override this method but call its parent
func run(cancel_token: Funky.CancellationToken)-> void:
	_cancel_token = cancel_token
func is_finished()-> bool: return true

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
