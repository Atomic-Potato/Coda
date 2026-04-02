extends SequenceAction

@export var energy_given: int

func run(cancel_token: Funky.CancellationToken)-> void:
	super.run(cancel_token)
	GlobalInfo.energy_count += energy_given
