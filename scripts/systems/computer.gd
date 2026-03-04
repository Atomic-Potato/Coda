class_name Computer extends Node

@export var _character_delay: float = 0.025
@export var _caret_delay: float = 0.5

@export_category("Components")
@export var _label_main: Label
@export var _label_secondary: Label
@export var _screen_area: Control
@export var _teeny_tiny_star: PackedScene

var _is_blink: bool = true

func _ready():
	_label_main.text = ""
	_label_secondary.text = ""
	Events.global_info.galaxy_changed.connect(_on_galaxy_changed)
	Events.global_info.destination_galaxy_changed.connect(_on_destination_galaxy_changed)
	
	Events.global_info.star_changed.connect(_on_star_changed)
	Events.global_info.destination_star_changed.connect(_on_destination_star_changed)
	
	Events.energy_dashboard.launch_ended.connect(_clear_main)
	Events.map.tab_changed.connect(_on_map_tab_changed)
	Events.map.revealed_sector.connect(_show_tiny_stars)
	_blink()

func _clear_main()-> void: _write_text(_label_main, "", false)
func _clear_secondary()-> void: _write_text(_label_secondary, "", false)

func _on_galaxy_changed():
	_write_text(_label_secondary, "orbit: " + GlobalInfo.galaxy.name, false)
func _on_destination_galaxy_changed():
	var galaxy: Galaxy = GlobalInfo.destination_galaxy
	if not galaxy: return
	_write_text(
		_label_main, 
		"Dest:\n" + galaxy.name + "\nCores: " + str(galaxy.required_cores) \
		if galaxy else ""
	)

func _on_star_changed():
	_write_text(_label_secondary, GlobalInfo.star.name, false)
func _on_destination_star_changed():
	var star: Star = GlobalInfo.destination_star
	if not star: return
	var _name: String = star.name if star.is_explored else "unknown"
	_write_text(
		_label_main, 
		"Dest:\n" + _name + "\nEnergy: " + str(GlobalInfo.COST.STAR_LAUNCH) \
		if star else ""
	)

func _write_text(label: Label, text: String, is_stop_blink: bool = true)-> void:
	if is_stop_blink: _is_blink = false
	if not text.is_empty(): label.text = ''
	var index: int = 0
	while true:
		if text:
			label.text += text[index]
			index+=1
			if index == text.length():
				break
		else:
			if not label.text:
				break
			label.text = label.text.erase(label.text.length()-1)
		await get_tree().create_timer(_character_delay).timeout
	_is_blink = true
	
func _blink()->void:
	_is_blink = true
	while true:
		# ik its stupid fking scuffed ahh solution, but fuk u thats why
		while not _is_blink:
			await get_tree().create_timer(1).timeout
			
		_label_main.text = _label_main.text + "|"
		await get_tree().create_timer(_caret_delay).timeout
		if _label_main.text.ends_with("|"):
			_label_main.text = _label_main.text.trim_suffix("|")
			await get_tree().create_timer(_caret_delay).timeout

func _on_map_tab_changed(tab: Tab)-> void:
	if not tab is MapSectors: return
	tab = tab as MapSectors
	_show_tiny_stars(tab.get_normalized_stars_positions())

func _show_tiny_stars(normalized_positions: Array[Vector2])-> void:
	for child: TeenyTinyStar in _screen_area.get_children():
		child.queue_free()
	for point: Vector2 in normalized_positions:
		var star: TeenyTinyStar = _teeny_tiny_star.instantiate()
		_screen_area.add_child(star)
		star.position = point * _screen_area.size
	
