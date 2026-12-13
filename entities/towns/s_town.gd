class_name Town
extends RefCounted

var index: int = 0
var display_name: String = ""
var map_position := Vector2.ZERO
var connections: Array[Town] = []
var jobs: Array[Job] = []
var stocked: bool = false
var gambled_day: int = 0


func gambled_today() -> bool:
	return gambled_day == DayManager.day
