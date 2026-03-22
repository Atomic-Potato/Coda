## class_name funky
extends Node

func is_mouse_over(node: Control) -> bool:
	var local_mouse := node.get_local_mouse_position()
	return Rect2(Vector2.ZERO, node.size).has_point(local_mouse) 

var _dummy_signal: Signal ## NOTE: i made this so i wouldnt create a signal each call
func write_cascading_text(label: Label, text: String,
delay: float = 0.025, cancel_token: CancellationToken = null, 
signal_on_char: Signal = _dummy_signal, force_write: bool = false)-> void:
	if text == label.text and not force_write: return
	if not text.is_empty(): label.text = ''
	var index: int = 0
	while true:
		if cancel_token and cancel_token.is_canceled: return
		if text:
			label.text += text[index]
			index+=1
			signal_on_char.emit()
			if index == text.length():
				break
		else:
			if not label.text:
				break
			label.text = label.text.erase(label.text.length()-1)
			signal_on_char.emit()
		await get_tree().create_timer(delay).timeout

## Returns the distance of current from target between 0 and 1
## (Do not flip the range btw)
func get_distance_from_target(current: float, target: float, range_start: float, range_end:float)-> float:
	var distance: float
	if current < target:
		distance = remap(current, range_start, target, 0, 1)
	else:
		distance = remap(current, target, range_end, 1, 0)
	return distance

func get_ticks_sec()-> float: return Time.get_ticks_msec() * 0.001

## Used to cancel coroutines
class CancellationToken:
	var is_canceled: bool = false
	var is_job_done: bool = false
	
	func CancellationToken():
		pass






#
