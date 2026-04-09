class_name Computer extends Node

const LEFT: int = 0 
const RIGHT: int = 1 
const UP: int = 2
const DOWN: int = 3 

@export var _character_delay: float = 0.025
@export var _caret_delay: float = 0.5

@export_category("Components")
@export var _label_main: Label
@export var _label_secondary: Label
@export var _screen_area: Control
@export var _teeny_tiny_star: PackedScene
## left: 0 right: 1 up: 2 down: 3
@export var _selection_line: Array[Line2D]
@export var _selection_margin: int = 3
@export var _selection_anim: AnimationPlayer
@export var _visuals_parent: Control

var _is_blink: bool = true
var _stars_normalized_positions: Array[Vector2]

var _main_display: WritingDisplay = WritingDisplay.new()
var _secondary_display: WritingDisplay = WritingDisplay.new()
var _center_display: WritingDisplay = WritingDisplay.new()

func _ready():
	_label_main.text = ""
	_label_secondary.text = ""
	
	_main_display.label = _label_main
	_main_display.signal_on_char_write = Events.small_puter.character_written_main
	_main_display.erase_delay = 2.25
	_secondary_display.label = _label_secondary
	_secondary_display.signal_on_char_write = Events.small_puter.character_written_secondary
	
	Events.global_info.galaxy_changed.connect(_on_galaxy_changed)
	Events.global_info.destination_galaxy_changed.connect(_on_destination_galaxy_changed)
	Events.global_info.star_changed.connect(_on_star_changed)
	Events.global_info.destination_star_changed.connect(_on_destination_star_changed)
	Events.global_info.destination_cleared.connect(_clear_main)
	Events.global_info.grace_jump_changed.connect(_on_grace_jump_changed)
	
	Events.energy_dashboard.launch_ended.connect(_clear_main)
	Events.map.tab_changed.connect(_on_map_tab_changed)
	Events.map.star_selected.connect(_on_star_selected)
	Events.map.revealed_sector.connect(_on_reavled_sector)
	
	_blink()

func _clear_main()-> void: _write_text(_main_display, "", false)
func _clear_secondary()-> void: _write_text(_secondary_display, "", false)

func _on_galaxy_changed():
	_write_text(_secondary_display, "orbit: " + ctxt.global_info.galaxy.name, false)
func _on_destination_galaxy_changed():
	var galaxy: Galaxy = ctxt.global_info.destination_galaxy
	if not galaxy: return
	_write_text(
		_main_display, 
		"Dest:\n" + galaxy.name + "\nCores: " + str(galaxy.required_cores) \
		if galaxy else ""
	)

func _on_star_changed():
	_write_text(_secondary_display, ctxt.global_info.star.name, false)
func _on_destination_star_changed():
	var star: Star = ctxt.global_info.destination_star
	if not star: return
	var _name: String = star.name if star.is_explored else "unknown"
	_write_text(
		_main_display, 
		"Dest:\n" + _name + "\nEnergy: " + str(ctxt.global_info.COST.STAR_LAUNCH) \
		if star else ""
	)

func _write_text(display: WritingDisplay, text: String, is_stop_blink: bool = true)-> void:
	if is_stop_blink: _is_blink = false
	
	_visuals_parent.modulate.a = 0
	display.label.self_modulate.a = 1
	display.refresh_token()
	await ctxt.funky.write_cascading_text(
		display.label, text, _character_delay, display.cancel_token, 
		display.signal_on_char_write, false, display.erase_delay)
	if not get_tree(): return
	await get_tree().create_timer(1).timeout
	if _visuals_parent.modulate.a == 1 and display.label == _label_main:
		display.label.self_modulate.a = 0
	_visuals_parent.modulate.a = 1
	
	_is_blink = true
	
func _blink()->void:
	_is_blink = true
	while true:
		# ik its stupid fking scuffed ahh solution, but fuk u thats why
		while not _is_blink:
			if not get_tree(): return
			await get_tree().create_timer(1).timeout
			
		_label_main.text = _label_main.text + "|"
		if not get_tree(): return
		await get_tree().create_timer(_caret_delay).timeout
		if _label_main.text.ends_with("|"):
			_label_main.text = _label_main.text.trim_suffix("|")
			if not get_tree(): return
			await get_tree().create_timer(_caret_delay).timeout

func _on_reavled_sector(stars_normalized_positions: Array[Vector2])-> void:
	_stars_normalized_positions = stars_normalized_positions
	_show_tiny_stars()

func _on_map_tab_changed(tab: Tab, prev_tab: Tab)-> void:
	if not (tab is MapSectors or tab is MapStar): 
		_visuals_parent.hide()
		_label_main.self_modulate.a = 1
		return
	_visuals_parent.show()
	_label_main.self_modulate.a = 0
	_show_tiny_stars()
	_selection_anim.play('flicker_selection', -1, 2)

func _show_tiny_stars()-> void:
	for child in _visuals_parent.get_children():
		if child is TeenyTinyStar: child.queue_free()
	for point: Vector2 in _stars_normalized_positions:
		var star: TeenyTinyStar = _teeny_tiny_star.instantiate()
		_visuals_parent.add_child(star)
		_visuals_parent.move_child(star, 0)
		star.position = Vector2i(point * _screen_area.size)
	
func _on_star_selected(star: Star, normalized_position: Vector2)-> void:
	var pos: Vector2i = normalized_position * _screen_area.size + Vector2.ONE
	
	_selection_line[LEFT].set_point_position(0, Vector2(0, pos.y))
	_selection_line[LEFT].set_point_position(1, 
		Vector2i(pos.x - _selection_margin + .5, pos.y))
	
	_selection_line[RIGHT].set_point_position(0, Vector2(_screen_area.size.x, pos.y))
	_selection_line[RIGHT].set_point_position(1,
		Vector2i(pos.x + _selection_margin - .5, pos.y))
	
	_selection_line[UP].set_point_position(0, Vector2(pos.x, 0))
	_selection_line[UP].set_point_position(1,
		Vector2i(pos.x, pos.y - _selection_margin + .5))
	
	_selection_line[DOWN].set_point_position(0, Vector2(pos.x, _screen_area.size.y))
	_selection_line[DOWN].set_point_position(1,
		Vector2i(pos.x, pos.y + _selection_margin - .5))
	
	_selection_anim.play('flicker_selection', -1, 2)

class WritingDisplay: 
	var label: Label
	var signal_on_char_write: Signal
	var cancel_token: Funky.CancellationToken = Funky.CancellationToken.new()
	var erase_delay: float = -1
	
	func refresh_token()-> void:
		cancel_token.is_canceled = true
		cancel_token = Funky.CancellationToken.new()

func _on_grace_jump_changed()-> void:
	if ctxt.global_info.grace_jump == ctxt.global_info.GraceJump.AVAILABLE:
		_write_text(_main_display, "energy depleted\nemergency jump: ready\nuse it wisely")
	elif ctxt.global_info.grace_jump == ctxt.global_info.GraceJump.UNAVAILABLE:
		_write_text(_main_display, "emergency jump: deactivated")

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
