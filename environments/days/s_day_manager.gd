extends Node

signal day_started(day: int)

const DAY_LENGTH: float = 300.0
const START_TIME: float = 0.25

var day: int = 1
var time_of_day: float = START_TIME


func _process(delta: float) -> void:
	time_of_day += delta / DAY_LENGTH
	if time_of_day >= 1.0:
		time_of_day -= 1.0
		day += 1
		day_started.emit(day)


@warning_ignore("integer_division")
func clock_text() -> String:
	var minutes: int = floori(time_of_day * 24.0 * 60.0)
	return "%02d:%02d" % [minutes / 60, minutes % 60]
