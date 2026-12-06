extends CanvasLayer

var _button_for_weather: Dictionary[Weather, Button] = {}

@onready var _buttons: VBoxContainer = %Buttons


func _ready() -> void:
	var group := ButtonGroup.new()
	for weather in WeatherManager.weathers:
		var button := Button.new()
		button.text = weather.display_name
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.button_pressed = weather == WeatherManager.current_weather
		button.pressed.connect(WeatherManager.set_weather.bind(weather))
		_buttons.add_child(button)
		_button_for_weather[weather] = button
	WeatherManager.weather_changed.connect(_on_weather_changed)


func _on_weather_changed(weather: Weather) -> void:
	for button_weather in _button_for_weather:
		_button_for_weather[button_weather].set_pressed_no_signal(button_weather == weather)
