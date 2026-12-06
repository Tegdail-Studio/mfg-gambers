extends Node

signal region_changed(region: Region)

var regions: Array[Region] = [
	preload("res://environments/regions/region_snowy.tres"),
	preload("res://environments/regions/region_plains.tres"),
	preload("res://environments/regions/region_desert.tres"),
	preload("res://environments/regions/region_mountains.tres"),
]
var current_region: Region = regions[0]


func set_region(region: Region) -> void:
	if region == current_region:
		return
	current_region = region
	region_changed.emit(region)
