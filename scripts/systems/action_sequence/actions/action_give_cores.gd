extends SequenceAction

@export var cores_given: int

func run(cancel_token: Funky.CancellationToken)-> void:
	super.run(cancel_token)
	ctxt.global_info.energy_cores += cores_given
