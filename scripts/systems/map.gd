class_name Map extends Control

const ANIM_OPEN: StringName = "open_map"
const ANIM_CLOSE: StringName = "close_map"

var _texture_rects_galaxies: Array[TextureRect]
var _player_galaxy_index: int = 0
var _current_displayed_galaxy_index: int = 0
var _selected_galaxy_index: int = 0

## The y position range for grabbing and dragging the computer sprite 
@export var _dragging_range: Vector2
@export var _drag_hitbox: Control
@export_category("Components")
@export var _label_galaxy_name: Label
@export var _anim_player: AnimationPlayer
@export var _button_open: Button
@export var _button_close: Button
@export var _tabs_manager: TabsManager
@export var _super_computer_parent: Control
@export var _super_computer_sprite: AnimatedSprite2D
@export_category("Galaxy Tab")
@export var _galaxies_display_parent: Node
@export var _button_next_galaxy: ShipButton
@export var _button_prev_galaxy: ShipButton
@export var _button_select: ShipButton
@export var _resource_galaxies: Array[Galaxy]


var _is_open: bool
var _previous_mouse_poisition: Vector2
var _is_mouse_over_grab: bool
var _is_dragging: bool

func get_player_galaxy()-> Galaxy: return _resource_galaxies[_player_galaxy_index]
func get_selected_galaxy()-> Galaxy: return _resource_galaxies[_selected_galaxy_index]

func _ready():
	call_deferred("_ready_deffered")
	Events.energy_dashboard.launch_ended.connect(_on_galaxy_reached)
	Events.energy_dashboard.launched.connect(play_close)
	
	_super_computer_sprite.play('default')
	_button_next_galaxy.toggle_disabled(false)
	_button_prev_galaxy.toggle_disabled(false)
	
	_drag_hitbox.mouse_entered.connect(func(): _is_mouse_over_grab = true)
	_drag_hitbox.mouse_exited.connect(func(): _is_mouse_over_grab = false)

func _ready_deffered():
	print('TODO: fix open and closing map')
	
	_button_next_galaxy.button.pressed.connect(_display_next_galaxy)
	_button_prev_galaxy.button.pressed.connect(_display_prev_galaxy)

	Events.global_info.destination_galaxy_changed.connect(_update_select_button)
	Events.global_info.galaxy_changed.connect(_update_select_button)
	
	_button_select.button.pressed.connect(_select_currently_displayed_galaxy)
	
	_create_galaxies()
	_player_galaxy_index = 0
	GlobalInfo.galaxy = get_player_galaxy()
	_display_galaxy(0)

func _process(_delta):
	_update_computer_dragging()
	_previous_mouse_poisition = get_global_mouse_position()

func _update_computer_dragging()-> void:
	if _is_dragging:
		if Input.is_action_just_released("tap"):
			_is_dragging = false
		else:
			var offset: float = get_global_mouse_position().y - _previous_mouse_poisition.y
			_super_computer_parent.position.y = clamp(
				_super_computer_parent.position.y + offset, 
				_dragging_range.x, _dragging_range.y)
	else:
		if _is_mouse_over_grab and Input.is_action_just_pressed("tap"):
			_is_dragging = true

func play_open(force: bool = false):
	if force or (not _is_open and not _anim_player.is_playing()):
		if _anim_player.is_playing(): await _anim_player.animation_finished
		_anim_player.play(ANIM_OPEN)
		_tabs_manager.current_active_tab.show()
func play_close(force: bool = false):
	if force or (_is_open and not _anim_player.is_playing()):
		if _anim_player.is_playing(): await _anim_player.animation_finished
		_anim_player.play(ANIM_CLOSE)
		if _anim_player.is_playing(): await _anim_player.animation_finished
		print('TODO: Fix hiding tab')
		#_tabs_manager.current_active_tab.hide()
 
func open():
	_is_open = true
	Events.map.opened.emit(_is_open)
func close():
	_is_open = false
	Events.map.opened.emit(_is_open)

func _create_galaxies():
	for galaxy: Galaxy in _resource_galaxies:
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
	GlobalInfo.destination_galaxy = get_selected_galaxy()

func _display_galaxy(index: int):
	_texture_rects_galaxies[_current_displayed_galaxy_index].hide()
	_label_galaxy_name.text = _resource_galaxies[index].name
	_texture_rects_galaxies[index].show()
	_current_displayed_galaxy_index = index
	_update_select_button()

func _display_next_galaxy():
	if _current_displayed_galaxy_index + 1 < _resource_galaxies.size():
		_display_galaxy(_current_displayed_galaxy_index + 1)
func _display_prev_galaxy():
	if _current_displayed_galaxy_index - 1 >= 0:
		_display_galaxy(_current_displayed_galaxy_index - 1)

func _on_galaxy_reached()-> void:
	if GlobalInfo.destination_galaxy:
		GlobalInfo.galaxy = GlobalInfo.destination_galaxy
		GlobalInfo.clear_destination()
		_player_galaxy_index = _selected_galaxy_index
		_unselect_galaxy()


func _update_select_button()-> void:
	var displayed_galaxy: Galaxy = _resource_galaxies[_current_displayed_galaxy_index]
	if displayed_galaxy \
	and displayed_galaxy != GlobalInfo.destination_galaxy \
	and displayed_galaxy != GlobalInfo.galaxy:
		_button_select.toggle_disabled(false)
	else:
		_button_select.toggle_disabled(true) 
	
	
	
	
	
