class_name Weather
extends Resource

@export var display_name: String = ""
@export var effect_scene: PackedScene
@export var allowed_regions: Array[Region] = []
@export_range(0.0, 5.0, 0.1) var weight: float = 1.0
@export var adhesion_multiplier: float = 1.0
@export var brake_multiplier: float = 1.0
@export var cooling_multiplier: float = 1.0
@export var drag_multiplier: float = 1.0
@export var rolling_resistance_multiplier: float = 1.0


func can_occur_in(region: Region) -> bool:
	return allowed_regions.is_empty() or allowed_regions.has(region)
