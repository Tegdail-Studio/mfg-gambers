class_name Town
extends RefCounted

var index: int = 0
var display_name: String = ""
var position_x: float = 0.0
var building_seed: int = 0
var jobs: Array[Job] = []
var stocked: bool = false
var gambled_day: int = 0


func gambled_today() -> bool:
	return gambled_day == DayManager.day
