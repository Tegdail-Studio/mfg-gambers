class_name Powerup
extends Resource

@export var display_name: String = ""
@export_multiline var description: String = ""

@export_group("Train")
@export var traction_multiplier: float = 1.0
@export var adhesion_multiplier: float = 1.0
@export var brake_multiplier: float = 1.0
@export var drag_multiplier: float = 1.0
@export var rolling_resistance_multiplier: float = 1.0
@export var heat_multiplier: float = 1.0
@export var cooling_multiplier: float = 1.0
@export var damage_multiplier: float = 1.0

@export_group("Jobs")
@export var reward_multiplier: float = 1.0
@export var time_limit_multiplier: float = 1.0
@export var fine_multiplier: float = 1.0

@export_group("Gambling")
@export var wins_ties: bool = false
@export var loses_ties: bool = false
