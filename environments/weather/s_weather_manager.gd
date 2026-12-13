extends Node

signal weather_changed(weather: Weather)

const MIN_DURATION: float = 20.0
const MAX_DURATION: float = 45.0

var weathers: Array[Weather] = [
	preload("res://environments/weather/res_weather_none.tres"),
	preload("res://environments/weather/res_weather_rain.tres"),
	preload("res://environments/weather/res_weather_snow.tres"),
	preload("res://environments/weather/res_weather_wind.tres"),
	preload("res://environments/weather/res_weather_sandstorm.tres"),
	preload("res://environments/weather/res_weather_hail.tres"),
]
var current_weather: Weather = weathers[0]

var _rng := RandomNumberGenerator.new()
var _timer := Timer.new()
var _saved_weather: Weather


func _ready() -> void:
	_rng.randomize()
	_timer.one_shot = true
	_timer.timeout.connect(roll_weather)
	add_child(_timer)
	RegionManager.region_changed.connect(_on_region_changed)
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	roll_weather()
	_save_day_state()


func set_weather(weather: Weather) -> void:
	DataManager.data.current_weather = weathers.find(weather)
	if weather == current_weather:
		return
	current_weather = weather
	weather_changed.emit(weather)


func roll_weather() -> void:
	_timer.start(_rng.randf_range(MIN_DURATION, MAX_DURATION))
	var options: Array[Weather] = Array(weathers.filter(_can_occur_here), TYPE_OBJECT, &"Resource", Weather)
	if options.size() > 1:
		options.erase(current_weather)
	var weights := PackedFloat32Array()
	for weather in options:
		weights.append(weather.weight)
	set_weather(options[_rng.rand_weighted(weights)])


func _can_occur_here(weather: Weather) -> bool:
	return weather.can_occur_in(RegionManager.current_region)


func _on_region_changed(region: Region) -> void:
	if not current_weather.can_occur_in(region):
		roll_weather()


func _save_day_state() -> void:
	_saved_weather = current_weather


func _restore_day_state() -> void:
	_timer.start(_rng.randf_range(MIN_DURATION, MAX_DURATION))
	set_weather(_saved_weather)
