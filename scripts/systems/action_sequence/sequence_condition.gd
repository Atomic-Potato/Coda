class_name SequenceCondition extends SequenceObject

@export var true_squence: Sequence
@export var false_squence: Sequence

var _running_sequence: Sequence

func run(cancel_token: Funky.CancellationToken)-> void:
	super.run(cancel_token)
	if is_condition_met(): 
		_running_sequence = true_squence
		await true_squence.start(false, cancel_token)
	else: 
		_running_sequence = false_squence
		await false_squence.start(false, cancel_token)

func is_finished()-> bool:
	if not _running_sequence: return false
	return _running_sequence.is_finished()

## Only overide and implement this function, no need to override run()
func is_condition_met()-> bool: return true
