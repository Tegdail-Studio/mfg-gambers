extends Sprite2D

const MIN_TURN_STEP: float = 0.01
const MAX_TURN_STEP: float = 50.0

var _region_index: int = -1

@onready var tile_map: TileMapLayer = $"../TileMapLayer"


func _ready() -> void:
	DayManager.day_restarted.connect(_on_day_restarted.unbind(1))


func _process(_delta: float) -> void:
	if TownManager.stops.is_empty():
		return
	var target: Vector2 = TownManager.map_position(TownManager.train_x)
	var step: float = position.distance_to(target)
	if step > MIN_TURN_STEP and step < MAX_TURN_STEP:
		rotation = (target - position).angle() + PI / 2.0
	position = target
	_update_region()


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


func _on_day_restarted() -> void:
	_region_index = -1
