class_name TabGalaxy extends Tab

@export var _label_galaxy_name: Label
@export var _label_state: Label
@export var _galaxies_display_parent: Node
@export var _galaxies: Array[Galaxy]

var _texture_rects_galaxies: Array[TextureRect]
var _player_galaxy_index: int = 0
var _current_displayed_galaxy_index: int = 0
var _selected_galaxy_index: int = 0

func get_player_galaxy()-> Galaxy: return _galaxies[_player_galaxy_index]
func get_selected_galaxy()-> Galaxy: return _galaxies[_selected_galaxy_index]

var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
	Events.energy_dashboard.launch_ended.connect(_on_galaxy_reached)
	Events.global_info.energy_cores_changed.connect(_update_galaxies_states)
	_update_galaxies_states()
	call_deferred("_ready_deffered")

func _ready_deffered()-> void:
	_button_computer_right.button.pressed.connect(_display_next_galaxy)
	_button_computer_left.button.pressed.connect(_display_prev_galaxy)

	Events.global_info.destination_galaxy_changed.connect(_update_select_button)
	Events.global_info.galaxy_changed.connect(_update_select_button)
	
	_button_computer_select.button.pressed.connect(_select_currently_displayed_galaxy)
	
	_create_galaxies()
	_player_galaxy_index = 0
	ctxt.global_info.galaxy = get_player_galaxy()
	_display_galaxy(0)


func on_show_tab()-> void:
	_update_arrow_buttons()
	_update_select_button()

func _create_galaxies():
	for galaxy: Galaxy in _galaxies:
		galaxy.entry_sequence = galaxy.entry_sequence_scene.instantiate()
		add_child(galaxy.entry_sequence)
		var texture: TextureRect = TextureRect.new()
		texture.texture = galaxy.texture_medium
		texture.hide()
		texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_galaxies_display_parent.add_child(texture)
		_texture_rects_galaxies.append(texture)

func _unselect_galaxy():
	_selected_galaxy_index = -1

func _select_currently_displayed_galaxy():
	_selected_galaxy_index = _current_displayed_galaxy_index
	ctxt.global_info.destination_galaxy = get_selected_galaxy()

func _display_galaxy(index: int):
	_texture_rects_galaxies[_current_displayed_galaxy_index].hide()
	_label_galaxy_name.text = _galaxies[index].name
	_texture_rects_galaxies[index].show()
	_current_displayed_galaxy_index = index
	
	if index == _player_galaxy_index or _galaxies[index].state == Galaxy.State.REACHABLE:
		_label_state.text = ''
		_texture_rects_galaxies[index].modulate.a = 1
	else:
		_label_state.text = Galaxy.State.find_key(_galaxies[index].state)
		_texture_rects_galaxies[index].modulate.a = .15
	
	_update_select_button()
	_update_arrow_buttons()
	Events.map.updated_screen.emit()

func _display_next_galaxy():
	if _current_displayed_galaxy_index + 1 < _galaxies.size():
		_display_galaxy(_current_displayed_galaxy_index + 1)
func _display_prev_galaxy():
	if _current_displayed_galaxy_index - 1 >= 0:
		_display_galaxy(_current_displayed_galaxy_index - 1)

func _on_galaxy_reached()-> void:
	if ctxt.global_info.destination_galaxy:
		ctxt.global_info.galaxy = ctxt.global_info.destination_galaxy
		ctxt.global_info.clear_destination()
		_player_galaxy_index = _selected_galaxy_index
		_unselect_galaxy()

func _update_arrow_buttons()-> void:
	if not visible: return
	if _current_displayed_galaxy_index == 0:
		_button_computer_left.toggle_disabled(true)
	else:
		_button_computer_left.toggle_disabled(false)
	
	if _current_displayed_galaxy_index >= _texture_rects_galaxies.size() - 1:
		_button_computer_right.toggle_disabled(true)
	else:
		_button_computer_right.toggle_disabled(false)

func _update_select_button()-> void:
	if not visible: return
	var displayed_galaxy: Galaxy = _galaxies[_current_displayed_galaxy_index]
	if displayed_galaxy \
	and displayed_galaxy != ctxt.global_info.destination_galaxy \
	and displayed_galaxy != ctxt.global_info.galaxy \
	and displayed_galaxy.state == Galaxy.State.REACHABLE:
		_button_computer_select.toggle_disabled(false)
	else:
		_button_computer_select.toggle_disabled(true) 

func _update_galaxies_states()-> void:
	for i in range(_galaxies.size()):
		if i == _player_galaxy_index + 1 and ctxt.global_info.energy_cores == ctxt.global_info.MAX_CORES:
			_galaxies[i].state = Galaxy.State.REACHABLE
		elif i <= _player_galaxy_index:
			_galaxies[i].state = Galaxy.State.VISITED
		else:
			_galaxies[i].state = Galaxy.State.UNREACHABLE
