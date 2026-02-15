class_name Sector extends Control

const ANIM_SECTOR_NEIGHBOR_FLASH = 'sector_neighbor_flash'

@export var _button: Button
@export var _label_neighbors_count: Label
@export var _label_flash: Label
@export var _anim_player: AnimationPlayer
var _is_revealed: bool;

signal on_reveal(neighbors: int)
var is_toggle_on_reveal: bool
var star_indicators: Array[StarIndicator]
var neighbors_count: int:
	set(value):
		neighbors_count = value
		_label_neighbors_count.text = \
			str(value) + '*' if star_indicators.size() > 0 \
			else str(value)

func _ready():
	_button.button_up.connect(_reveal)
	_label_neighbors_count.hide()

func _reveal()-> void:
	if not _is_can_reveal():
		return
	_is_revealed = true
	_button.hide()
	GlobalInfo.energy_count -= GlobalInfo.COST.SECTOR
	if neighbors_count > 0:
		_label_flash.text = \
			str(neighbors_count) + '*' if star_indicators.size() > 0 \
			else str(neighbors_count)
		_anim_player.play(ANIM_SECTOR_NEIGHBOR_FLASH)
	on_reveal.emit(neighbors_count)
	for indicator: StarIndicator in star_indicators:
		indicator.position += _get_rand_offset()
		add_child(indicator)
	if is_toggle_on_reveal:
		toggle_neighbors_view(true)

func _is_can_reveal()-> bool:
	return GlobalInfo.energy_count > 0 \
		and GlobalInfo.energy_count >= GlobalInfo.COST.SECTOR

func toggle_neighbors_view(toggle_on: bool)-> void:
	if not _is_revealed: return
	if toggle_on:
		_label_neighbors_count.show()
		for star: StarIndicator in star_indicators: star.hide()
	else:
		_label_neighbors_count.hide()
		for star: StarIndicator in star_indicators: star.show()

func _get_rand_offset()-> Vector2:
	return Vector2(
		randi_range(-_button.size.x/2 + 4, _button.size.x/2 - 4),
		randi_range(-_button.size.y/2 + 4, _button.size.y/2 - 4),
	)
	
	
	
	
	
