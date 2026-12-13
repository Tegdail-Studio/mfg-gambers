extends Sprite2D

@onready var tile_map: TileMapLayer = $"../TileMapLayer"


func _process(_delta: float) -> void:
	DataManager.data.current_region = tile_map.get_cell_tile_data(tile_map.local_to_map(position)).get_custom_data("Region")
	if DataManager.data.current_route.size() == 2:
		position = DataManager.data.current_route[0].position
