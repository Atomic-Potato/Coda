class_name Sector extends Control

const ANIM_SECTOR_NEIGHBOR_FLASH = 'sector_neighbor_flash'

@export var _button: Button
@export var _label_neighbors_count: Label
@export var _label_flash: Label
@export var _anim_player: AnimationPlayer
var is_revealed: bool;

signal on_reveal(sector: Sector)
var is_toggle_on_reveal: bool
var star_indicators: Array[StarIndicator]
var neighbors_count: int:
	set(value):
		neighbors_count = value
		_label_neighbors_count.text = \
			str(value) + '*' if star_indicators.size() > 0 \
			else str(value)

var _prev_is_hovered: bool

var ctxt: Context
var initialized: bool = false
func initialize(context: Context = null):
	self.ctxt = context
	_label_neighbors_count.hide()
	initialized = true

func _process(_delta):
	if not initialized or not is_visible_in_tree(): return
	if ctxt.funky.is_mouse_over(_button):
		if Input.is_action_just_released('left_mouse') or Input.is_action_just_released('right_mouse'):
			_update_button()
	if _button.is_hovered() != _prev_is_hovered:
		if _prev_is_hovered == false: 
			Events.map.hovered_over_sector.emit()
	_prev_is_hovered = _button.is_hovered()

func _update_button()-> void:
	if not _button.visible: return
	if Input.is_action_just_released('left_mouse') and not _button.disabled:
		_reveal()
	elif Input.is_action_just_released('right_mouse'):
		_toggle_disable()

func _toggle_disable()-> void:
	_button.disabled = not _button.disabled
	Events.map.sector_toggle_disabled.emit(not _button.disabled, self)

func _reveal()-> void:
	if not _is_can_reveal():
		return
	is_revealed = true
	_button.hide()
	ctxt.global_info.energy_count -= ctxt.global_info.COST.SECTOR
	if neighbors_count >= 0:
		_label_flash.text = \
			str(neighbors_count) + '*' if star_indicators.size() > 0 \
			else str(neighbors_count)
		_anim_player.play(ANIM_SECTOR_NEIGHBOR_FLASH)
	for indicator: StarIndicator in star_indicators:
		indicator.position += _get_rand_offset()
		add_child(indicator)
	if is_toggle_on_reveal:
		toggle_neighbors_view(true)
	on_reveal.emit(self)
	Events.map.sector_revealed.emit(self)

func _is_can_reveal()-> bool:
	return ctxt.global_info.energy_count > 0 \
		and ctxt.global_info.energy_count >= ctxt.global_info.COST.SECTOR

func toggle_neighbors_view(toggle_on: bool)-> void:
	if not is_revealed: return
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
	
	
	
	
	
