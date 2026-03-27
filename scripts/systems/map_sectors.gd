class_name MapSectors extends Tab

const ANIM_VIEW_FLASH = 'view_flash'

@export_range(0, 4, 1) 
var _random_stars_lumin_range: int = 1
@export_range(0, 100, 1) 
var _random_stars_amplitude_range: int = 100
@export_range(0, 100, 1) 
var _random_stars_frequency_range: int = 100
@export var _content_margin: Vector2i = Vector2i(2, 2)
@export var _star_view_title: String = 'STARS VIEW'
@export var _neighbors_view_title: String = 'NEIGHBORS VIEW'
@export_category('Components')
@export var _sectors_grid: GridContainer
@export var _sectors_area: Control
@export var _sector_scene: PackedScene
@export var _star_indicator_scene: PackedScene
@export var _random_star: Star
@export var _check_view_switcher: CheckButton
@export var _anim_player: AnimationPlayer
@export var _map_star: MapStar
@export var _map: Map
@export var _label_view_title: Label
@export var _label_view_update: Label

var _sectors: Array[Array]
var _row_sectors: Array[Sector]

func _ready():
	Events.global_info.galaxy_changed.connect(_load_sectors)
	_check_view_switcher.toggled.connect(_switch_view)
	_update_view_title(_check_view_switcher.button_pressed)

func _load_sectors()-> void:
	## Deleting old sectors
	_sectors.clear()
	_row_sectors.clear()
	for child: Node in _sectors_grid.get_children(): child.queue_free()
	
	## Setting up
	var sect_count = GlobalInfo.galaxy.sectors
	_sectors_grid.columns = sect_count
	var sector_size: Vector2i = Vector2i(
		absf(_sectors_area.size.x - sect_count + 1 - _content_margin.x)  / sect_count, 
		absf(_sectors_area.size.y - sect_count + 1 - _content_margin.y) / sect_count
	)
	
	print(sector_size)
	## adding new sectors
	for i: int in range(0, sect_count*sect_count):
		var sector: Sector = _sector_scene.instantiate()
		sector.custom_minimum_size = sector_size
		sector.size = sector_size
		sector.on_reveal.connect(_on_sector_revealed)
		_row_sectors.append(sector)
	var offset: int = 0
	
	## Create random stars
	for i: int in range(0, GlobalInfo.galaxy.dead_stars_count):
		_row_sectors[(i) % _row_sectors.size()]\
			.star_indicators.append(_forge_random_star())
		offset += 1
	## Append custom stars
	for i: int in range(0, GlobalInfo.galaxy.custom_stars.size()):
		var indicator: StarIndicator = _star_indicator_scene.instantiate()
		indicator.star = GlobalInfo.galaxy.custom_stars[i]
		indicator.selected_star.connect(_select_star)
		_row_sectors[(i + offset) % _row_sectors.size()]\
			.star_indicators.append(indicator)
	
	## building the grid
	_row_sectors.shuffle()
	for i: int in range(0, _row_sectors.size(), sect_count):
		_sectors.append(_row_sectors.slice(i, i + sect_count))
	for sect: Sector in _row_sectors: _sectors_grid.add_child(sect)
	
	## Finding the sectors neighbors count
	for i: int in range(0, sect_count):
		for j: int in range(0, sect_count):
			_sectors[i][j].neighbors_count = 0
			# imma go ooga booga for this one
			# top row
			if i-1 >= 0 and j-1 >= 0 and _sectors[i-1][j-1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			if i-1 >= 0 and _sectors[i-1][j].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			if i-1 >= 0 and j+1 < sect_count and _sectors[i-1][j+1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			# mid row
			if j-1 >= 0 and _sectors[i][j-1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			if j+1 < sect_count and _sectors[i][j+1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			# bottom
			if i+1 < sect_count and j-1 >= 0 and _sectors[i+1][j-1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			if i+1 < sect_count and _sectors[i+1][j].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1
			if i+1 < sect_count and j+1 < sect_count and _sectors[i+1][j+1].star_indicators.size() > 0: _sectors[i][j].neighbors_count += 1

func _forge_random_star()-> StarIndicator:
	var indicator: StarIndicator = _star_indicator_scene.instantiate()
	indicator.star = _random_star.duplicate(true)
	indicator.selected_star.connect(_select_star)
	## Creating random name
	indicator.star.name = char(randi_range(65, 90)) + '-'
	indicator.star.name += str(randi_range(100, 999))
	indicator.star.lumin = randi_range(0, _random_stars_lumin_range)
	indicator.star.amplitude = randi_range(20, _random_stars_amplitude_range)
	indicator.star.frequency = randi_range(0, _random_stars_frequency_range)
	return indicator

func _switch_view(toggle_on: bool)-> void:
	for sector: Sector in _row_sectors:
		sector.is_toggle_on_reveal = toggle_on
		sector.toggle_neighbors_view(toggle_on)
	_update_view_title(toggle_on)
	Events.sound.tick.emit()

func _update_view_title(toggle_on: bool)-> void:
	_label_view_title.text = _star_view_title if not toggle_on else _neighbors_view_title
	if _view_update_token: _view_update_token.is_canceled = true 
	_label_view_update.text = ''

func _on_sector_revealed(sector: Sector)-> void:
	_flash_view_button(sector)
	_update_revealed_indicators()
	Events.map.revealed_sector.emit(
		_map.get_normalized_stars_positions()
	)

var _view_update_token: Funky.CancellationToken
func _flash_view_button(sector: Sector)-> void:
	if _view_update_token: _view_update_token.is_canceled = true
	_view_update_token = Funky.CancellationToken.new()
	var text: String
	if not _check_view_switcher.button_pressed and sector.star_indicators.size() == 0:
		text = '<view updated>'
	elif _check_view_switcher.button_pressed and sector.star_indicators.size() > 0:
		text = '<star found>' 
	Funky.write_cascading_text(
		_label_view_update, text, 0.005, _view_update_token, 
		Events.map.device_state_character_written, true, 1)
		

func _select_star(star: Star, indicator: StarIndicator)-> void:
	_map_star.star = star
	_map.selected_indicator_index = _map.revealed_indicators.find(indicator)
	Events.map.star_selected.emit(star, 
		_map.get_indicator_normalized_position(indicator))


func _update_revealed_indicators()-> void:
	_map.revealed_indicators.clear()
	var selected_indicator: StarIndicator
	if not _map.revealed_indicators.is_empty(): 
		selected_indicator = _map.revealed_indicators[_map.selected_indicator_index]
	
	for row: Array in _sectors:
		for sector: Sector in row:
			if not sector.is_revealed:
				continue
			for indicator: StarIndicator in sector.star_indicators:
				_map.revealed_indicators.append(indicator)
				
	if _map.selected_indicator_index != -1:
		_map.selected_indicator_index = -1
		for indicator: StarIndicator in _map.revealed_indicators:
			_map.selected_indicator_index += 1
			if indicator == selected_indicator: break


#
