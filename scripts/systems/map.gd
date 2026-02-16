class_name Map extends Control

const ANIM_OPEN: StringName = "open_map"
const ANIM_CLOSE: StringName = "close_map"

var _texture_rects_galaxies: Array[TextureRect]
var _player_galaxy_index: int = 0
var _current_displayed_galaxy_index: int = 0
var _selected_galaxy_index: int = 0

@export_category("Components")
@export var _label_galaxy_name: Label
@export var _anim_player: AnimationPlayer
@export var _button_open: Button
@export var _button_close: Button
@export var _tabs_manager: TabsManager
@export_category("Galaxy Tab")
@export var _galaxies_display_parent: Node
@export var _button_next_galaxy: Button
@export var _button_prev_galaxy: Button
@export var _button_select: Button
@export var _resource_galaxies: Array[Galaxy]


var _is_open: bool

func get_player_galaxy()-> Galaxy: return _resource_galaxies[_player_galaxy_index]
func get_selected_galaxy()-> Galaxy: return _resource_galaxies[_selected_galaxy_index]

func _ready():
    call_deferred("_ready_deffered")
    Events.energy_dashboard.launch_ended.connect(_on_galaxy_reached)
    Events.energy_dashboard.launched.connect(play_close)

func _ready_deffered():
    play_close(true)
    
    _tabs_manager.toggle_buttons_activity(false)
    
    _button_open.pressed.connect(play_open)
    _button_open.pressed.connect(
        func(): _tabs_manager.toggle_buttons_activity(true))
    _button_close.pressed.connect(play_close)
    _button_close.pressed.connect(
        func(): _tabs_manager.toggle_buttons_activity(false))
    
    _button_next_galaxy.pressed.connect(_display_next_galaxy)
    _button_prev_galaxy.pressed.connect(_display_prev_galaxy)
    
    Events.energy_dashboard.launch_ended.connect(_on_galaxy_reached)
    Events.global_info.destination_galaxy_changed.connect(_on_galaxy_deselect)
    
    _button_select.pressed.connect(_select_currently_displayed_galaxy)
    
    _create_galaxies()
    _player_galaxy_index = 0
    GlobalInfo.galaxy = get_player_galaxy()
    _display_galaxy(0)
    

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
        _tabs_manager.current_active_tab.hide()
 
func open():
    _is_open = true
    Events.map.opened.emit(_is_open)
func close():
    _is_open = false
    Events.map.opened.emit(_is_open)

func _create_galaxies():
    for galaxy: Galaxy in _resource_galaxies:
        var texture: TextureRect = TextureRect.new()
        texture.texture = galaxy.texture_large
        texture.hide()
        texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _galaxies_display_parent.add_child(texture)
        _texture_rects_galaxies.append(texture)

func _unselect_galaxy():
    _selected_galaxy_index = -1

func _select_currently_displayed_galaxy():
    _selected_galaxy_index = _current_displayed_galaxy_index
    GlobalInfo.destination_galaxy = get_selected_galaxy()
    _button_select.hide()

func _display_galaxy(index: int):
    _texture_rects_galaxies[_current_displayed_galaxy_index].hide()
    _label_galaxy_name.text = _resource_galaxies[index].name
    _texture_rects_galaxies[index].show()
    _current_displayed_galaxy_index = index
    if index == _player_galaxy_index or index == _selected_galaxy_index:
        _button_select.hide()
    else:
        _button_select.show()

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

func _on_galaxy_deselect()-> void:
    if not GlobalInfo.destination_galaxy:
        if _player_galaxy_index != _current_displayed_galaxy_index:
            _button_select.show()
