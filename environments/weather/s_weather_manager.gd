extends Node

signal weather_changed(weather: Weather)

var weathers: Array[Weather] = [
	preload("res://environments/weather/res_weather_none.tres"),
	preload("res://environments/weather/res_weather_rain.tres"),
	preload("res://environments/weather/res_weather_snow.tres"),
	preload("res://environments/weather/res_weather_wind.tres"),
	preload("res://environments/weather/res_weather_sandstorm.tres"),
	preload("res://environments/weather/res_weather_hail.tres"),
]
# The following is placeholder code
var current_weather: Weather = weathers[0]


func set_weather(weather: Weather) -> void:
	if weather == current_weather:
		return
	current_weather = weather
	weather_changed.emit(weather)
