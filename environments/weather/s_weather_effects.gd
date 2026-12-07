extends Node

var effect: Node


func _ready() -> void:
	WeatherManager.weather_changed.connect(_on_weather_changed)
	_on_weather_changed(WeatherManager.current_weather)


func _on_weather_changed(weather: Weather) -> void:
	if effect:
		effect.queue_free()
		effect = null
	if weather.effect_scene:
		effect = weather.effect_scene.instantiate()
		add_child(effect)
