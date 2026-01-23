class_name Map extends Control

const ANIM_OPEN: StringName = "open_map"
const ANIM_CLOSE: StringName = "close_map"

var texture_rects_galaxies: Array[TextureRect]
var current_galaxy_index: int = 0

@export var galaxies_parent: Node
@export var label_galaxy_name: Label
@export var anim_player: AnimationPlayer
@export var button_open: Button
@export var button_close: Button
@export var button_next_galaxy: Button
@export var button_prev_galaxy: Button
@export var resource_galaxies: Array[Galaxy]

var is_open: bool
 
func _ready():
	play_close(true)
	button_open.pressed.connect(play_open)
	button_close.pressed.connect(play_close)
	button_next_galaxy.pressed.connect(select_next_galaxy)
	button_prev_galaxy.pressed.connect(select_prev_galaxy)
	create_galaxies()
	select_galaxy(0)

func play_open(force: bool = false):
	if force or (not is_open and not anim_player.is_playing()):
		anim_player.play(ANIM_OPEN)
func play_close(force: bool = false):
	if force or (is_open and not anim_player.is_playing()):
		anim_player.play(ANIM_CLOSE)

func open():
	is_open = true
	Events.map.opened.emit(is_open)
func close():
	is_open = false
	Events.map.opened.emit(is_open)

func create_galaxies():
	for galaxy: Galaxy in resource_galaxies:
		var texture: TextureRect = TextureRect.new()
		texture.texture = galaxy.texture
		texture.hide()
		galaxies_parent.add_child(texture)
		texture_rects_galaxies.append(texture)

func select_galaxy(index: int):
	texture_rects_galaxies[current_galaxy_index].hide()
	label_galaxy_name.text = resource_galaxies[index].name
	texture_rects_galaxies[index].show()
	current_galaxy_index = index

func select_next_galaxy():
	if current_galaxy_index + 1 < resource_galaxies.size():
		select_galaxy(current_galaxy_index + 1)
func select_prev_galaxy():
	if current_galaxy_index - 1 >= 0:
		select_galaxy(current_galaxy_index - 1)
