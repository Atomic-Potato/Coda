extends SequenceAction

@export var cores_given: int

func run(cancel_token: Funky.CancellationToken)-> void:
	super.run(cancel_token)
	GlobalInfo.energy_cores += cores_given
