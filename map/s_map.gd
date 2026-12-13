extends CanvasLayer

const PICK_RADIUS: float = 40.0

var _cities: Array[City] = []

@onready var _click_catcher: Control = %ClickCatcher
@onready var _route_overlay: RouteOverlay = %RouteOverlay
@onready var _info_label: Label = %InfoLabel


func _ready() -> void:
	for node in get_children():
		if node is City:
			_cities.append(node)
	TownManager.build_network(_cities)
	_click_catcher.gui_input.connect(_on_click_catcher_gui_input)


func _process(_delta: float) -> void:
	if not visible:
		return
	var hovered: City = _city_at(_click_catcher.get_local_mouse_position())
	_route_overlay.hovered = TownManager.town_for_city(hovered) if hovered else null
	_route_overlay.queue_redraw()
	_info_label.text = _describe_route()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_map"):
		visible = not visible
		get_viewport().set_input_as_handled()


func _city_at(point: Vector2) -> City:
	for city in _cities:
		if city.position.distance_to(point) <= PICK_RADIUS:
			return city
	return null


func _describe_route() -> String:
	var destination: Town = TownManager.destination()
	if not destination:
		return "Click a city to choose your destination"
	var remaining: float = TownManager.stops.back().position_x - TownManager.train_x
	return "Destination: %s (%.2f km)\nClick another city to change course" % [
		destination.display_name,
		TownManager.to_km(remaining),
	]


func _on_click_catcher_gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var city: City = _city_at(click.position)
	if city:
		TownManager.set_destination(TownManager.town_for_city(city))
