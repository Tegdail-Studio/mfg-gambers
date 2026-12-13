@tool
extends Node2D

@export_tool_button("Reprocess Routes", "Path2D") var recaprocess_routes := _ready

var cities: Array[City]


func _ready() -> void:
	var siblings = get_parent().get_children()
	for node in siblings:
		if node.has_method("is_city"):
			cities.append(node)
	
	if not Engine.is_editor_hint():
		DataManager.data.cities = cities
		if DataManager.data.current_route.size() < 2:
			DataManager.data.current_route = [$"../Jamestown", $"../New Gont"]


func _draw() -> void:
	for city in cities:
		for connection in city.connections:
			draw_line(city.position, (connection.position + city.position) / 2, Color.WHITE, 14)
			draw_line(city.position, (connection.position + city.position) / 2, Color.BLACK, 10)
