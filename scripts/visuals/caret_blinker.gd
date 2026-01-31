extends Label

@export var delay: float = 0.5

func _ready():
	blink()

func blink()->void:
	while true:
		text = text + "|"
		await get_tree().create_timer(delay).timeout
		if text.ends_with("|"):
			text = text.trim_suffix("|")
			await get_tree().create_timer(delay).timeout
