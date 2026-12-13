class_name Stop
extends RefCounted

var town: Town
var position_x: float = 0.0


func _init(stop_town: Town, x: float) -> void:
	town = stop_town
	position_x = x
