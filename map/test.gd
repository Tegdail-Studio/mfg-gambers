extends Node2D


func _ready() -> void:
	var tile_map: TileMapLayer = get_node("../TileMapLayer")
	print(tile_map)
	var data := tile_map.get_cell_tile_data(tile_map.local_to_map(position))
	
	print(data.get_custom_data("Penis"))
