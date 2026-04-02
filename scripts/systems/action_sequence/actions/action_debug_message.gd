extends SequenceAction

@export_multiline
var message: String

func run(cancel_token: Funky.CancellationToken)-> void:
	super.run(cancel_token)
	print(message)
