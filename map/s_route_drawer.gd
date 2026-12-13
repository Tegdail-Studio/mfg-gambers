@tool
extends Node2D

var cities: Array[City]


func _ready() -> void:
	var siblings = get_parent().get_children()
	for node in siblings:
		if node.has_method("is_city"):
			cities.append(node)


func _draw() -> void:
	for city in cities:
		for connection in city.connections:
			draw_line(city.position, (connection.position + city.position) / 2, Color.WHITE, 14)
			draw_line(city.position, (connection.position + city.position) / 2, Color.BLACK, 10)
