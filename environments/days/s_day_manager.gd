extends Node

signal day_started(day: int)
signal day_restarted(day: int)
signal day_ended(day: int)

const DAY_LENGTH: float = 300.0
const START_HOUR: float = 5.0
const END_HOUR: float = 19.0

var day: int = 1
var hour: float = START_HOUR
var is_day_over: bool = false


func _process(delta: float) -> void:
	if is_day_over:
		return
	hour += (END_HOUR - START_HOUR) * delta / DAY_LENGTH
	if hour >= END_HOUR:
		hour = END_HOUR
		is_day_over = true
		get_tree().paused = true
		day_ended.emit(day)


func next_day() -> void:
	day += 1
	_resume()
	day_started.emit(day)
	DataManager.save_game()


func restart_day() -> void:
	_resume()
	day_restarted.emit(day)


@warning_ignore("integer_division")
func clock_text() -> String:
	var minutes: int = floori(hour * 60.0)
	return "%02d:%02d" % [minutes / 60, minutes % 60]


func _resume() -> void:
	hour = START_HOUR
	is_day_over = false
	get_tree().paused = false
