class_name Region
extends Resource

@export var display_name: String = ""
@export var ground_texture: Texture2D
@export_range(0.0, 0.15, 0.005) var grade_amplitude: float = 0.0
@export var adhesion_multiplier: float = 1.0
@export var rolling_resistance_multiplier: float = 1.0
@export var cooling_multiplier: float = 1.0
