extends Sprite2D

var _route: Array[City] = []
var _leg: int = 0
var _region_index: int = -1
var _saved_route: Array[City] = []
var _saved_leg: int = 0

@onready var tile_map: TileMapLayer = $"../TileMapLayer"


func _ready() -> void:
	var cities: Array[City] = []
	for node in get_parent().get_children():
		if node is City:
			cities.append(node)
	if cities.is_empty():
		return
	var start: City = cities.pick_random()
	_route = [start, _pick_next(start, null)]
	_leg = TownManager.leg_index(TownManager.train_x)
	position = start.position
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	_save_day_state()


func _process(_delta: float) -> void:
	if _route.size() != 2 or _route[1] == null:
		return
	var leg: int = TownManager.leg_index(TownManager.train_x)
	while _leg < leg:
		_advance()
		_leg += 1
	var progress: float = TownManager.leg_progress(TownManager.train_x)
	position = _route[0].position.lerp(_route[1].position, progress)
	_update_region()


func _save_day_state() -> void:
	_saved_route = _route.duplicate()
	_saved_leg = _leg


func _restore_day_state() -> void:
	_route = _saved_route.duplicate()
	_leg = _saved_leg
	_region_index = -1


func _advance() -> void:
	var from: City = _route[0]
	var arrived_at: City = _route[1]
	_route = [arrived_at, _pick_next(arrived_at, from)]


func _pick_next(city: City, came_from: City) -> City:
	var options: Array[City] = city.connections.duplicate()
	if options.size() > 1:
		options.erase(came_from)
	if options.is_empty():
		return null
	return options.pick_random()


func _update_region() -> void:
	var cell: Vector2i = tile_map.local_to_map(tile_map.to_local(global_position))
	var tile_data: TileData = tile_map.get_cell_tile_data(cell)
	if tile_data == null:
		return
	var region_index: int = tile_data.get_custom_data("Region")
	if region_index == _region_index:
		return
	_region_index = region_index
	DataManager.data.current_region = region_index
	RegionManager.set_region(RegionManager.regions[region_index])
	DataManager.data.current_region = tile_map.get_cell_tile_data(tile_map.local_to_map(position)).get_custom_data("Region")
	if DataManager.data.current_route.size() == 2:
		var origin: City = DataManager.data.current_route[0]
		var destination: City = DataManager.data.current_route[1]
		
		rotate(get_angle_to(destination.position) + PI/2)
		
		position = origin.position + Vector2(origin.position.distance_to(destination.position), 0).rotated(origin.get_angle_to(destination.position)) * DataManager.data.route_progress
		
		print(get_angle_to(destination.position))
