extends Sprite2D

@onready var tile_map: TileMapLayer = $"../TileMapLayer"


func _process(_delta: float) -> void:
	DataManager.data.current_region = tile_map.get_cell_tile_data(tile_map.local_to_map(position)).get_custom_data("Region")
	if DataManager.data.current_route.size() == 2:
		var origin: City = DataManager.data.current_route[0]
		var destination: City = DataManager.data.current_route[1]
		
		rotate(get_angle_to(destination.position) + PI/2)
		
		position = origin.position + Vector2(origin.position.distance_to(destination.position), 0).rotated(origin.get_angle_to(destination.position)) * DataManager.data.route_progress
		
		print(get_angle_to(destination.position))
