extends Node

var _effect: Node


func _ready() -> void:
	WeatherManager.weather_changed.connect(_on_weather_changed)
	_on_weather_changed(WeatherManager.current_weather)


func _on_weather_changed(weather: Weather) -> void:
	if _effect:
		_effect.queue_free()
		_effect = null
	if weather.effect_scene:
		_effect = weather.effect_scene.instantiate()
		add_child(_effect)
