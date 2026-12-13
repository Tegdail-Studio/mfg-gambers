extends Node

signal arrived(town: Town)
signal departed(town: Town)
signal route_changed

const FIRST_STOP_X: float = 0.0
const STOP_RANGE: float = 80.0
const STOP_SPEED: float = 12.0
const BUFFER_DISTANCE: float = 40.0
const PX_TO_KM: float = 0.12 / 3600.0
const MAP_TO_WORLD: float = 60.0

var towns: Array[Town] = []
var stops: Array[Stop] = []
var current_stop: Stop
var current_town: Town:
	get:
		return current_stop.town if current_stop else null
var train_x: float = 0.0

var _town_by_city: Dictionary[City, Town] = {}
var _saved_train_x: float = 0.0
var _saved_current_stop: Stop
var _saved_stops: Array[Stop] = []
var _saved_towns: Dictionary[Town, Dictionary] = {}


func _ready() -> void:
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))


func _exit_tree() -> void:
	_clear_network()


func build_network(cities: Array[City]) -> void:
	_clear_network()
	for city in cities:
		var town := Town.new()
		town.index = towns.size()
		town.display_name = city.name
		town.map_position = city.position
		towns.append(town)
		_town_by_city[city] = town
	for city in cities:
		for connection in city.connections:
			if _town_by_city.has(connection):
				_link(_town_by_city[city], _town_by_city[connection])
	train_x = FIRST_STOP_X
	if not towns.is_empty():
		var start: Town = towns.pick_random()
		var connected: Array[Town] = []
		for town in towns:
			if not town.connections.is_empty():
				connected.append(town)
		if not connected.is_empty():
			start = connected.pick_random()
		stops.append(Stop.new(start, FIRST_STOP_X))
		if not start.connections.is_empty():
			set_destination(start.connections.pick_random())
	_save_day_state()
	route_changed.emit()


func town_for_city(city: City) -> Town:
	return _town_by_city.get(city)


func set_destination(town: Town) -> bool:
	if stops.is_empty() or not town:
		return false
	var anchor_index: int = _anchor_index()
	var anchor: Stop = stops[anchor_index]
	var path: Array[Town] = find_path(anchor.town, town)
	if path.is_empty():
		return false
	stops.resize(anchor_index + 1)
	var x: float = anchor.position_x
	for i in range(1, path.size()):
		x += world_distance(path[i - 1], path[i])
		stops.append(Stop.new(path[i], x))
	route_changed.emit()
	return true


func destination() -> Town:
	if stops.is_empty():
		return null
	var last: Stop = stops.back()
	if last.position_x <= train_x + STOP_RANGE:
		return null
	return last.town


func upcoming_stops() -> Array[Stop]:
	if stops.is_empty():
		return []
	return stops.slice(_anchor_index())


func next_stop_after(x: float) -> Stop:
	for stop in stops:
		if stop.position_x + STOP_RANGE >= x and stop != current_stop:
			return stop
	return null


func previous_stop_before(x: float) -> Stop:
	var result: Stop = null
	for stop in stops:
		if stop.position_x + STOP_RANGE >= x:
			break
		result = stop
	return result


func update_train(x: float, speed: float) -> void:
	train_x = x
	if current_stop:
		if absf(x - current_stop.position_x) > STOP_RANGE:
			var left_town: Town = current_stop.town
			current_stop = null
			departed.emit(left_town)
		return
	if speed > STOP_SPEED:
		return
	var stop: Stop = next_stop_after(x)
	if stop and absf(x - stop.position_x) <= STOP_RANGE:
		current_stop = stop
		arrived.emit(stop.town)


func clamp_to_track(x: float) -> float:
	if stops.is_empty():
		return x
	var start: float = stops.front().position_x - BUFFER_DISTANCE
	var end: float = stops.back().position_x + BUFFER_DISTANCE
	return clampf(x, start, end)


func leg_index(x: float) -> int:
	var index: int = 0
	while index < stops.size() - 2 and stops[index + 1].position_x <= x:
		index += 1
	return index


func map_position(x: float) -> Vector2:
	if stops.is_empty():
		return Vector2.ZERO
	if stops.size() == 1:
		return stops[0].town.map_position
	var index: int = leg_index(x)
	var from: Stop = stops[index]
	var to: Stop = stops[index + 1]
	var progress: float = clampf(inverse_lerp(from.position_x, to.position_x, x), 0.0, 1.0)
	return from.town.map_position.lerp(to.town.map_position, progress)


func find_path(from: Town, to: Town) -> Array[Town]:
	var distances: Dictionary[Town, float] = {from: 0.0}
	var previous: Dictionary[Town, Town] = {}
	var open: Array[Town] = [from]
	while not open.is_empty():
		var town: Town = open[0]
		for candidate in open:
			if distances[candidate] < distances[town]:
				town = candidate
		open.erase(town)
		if town == to:
			break
		for neighbor in town.connections:
			var distance: float = distances[town] + world_distance(town, neighbor)
			if distance < distances.get(neighbor, INF):
				distances[neighbor] = distance
				previous[neighbor] = town
				if not open.has(neighbor):
					open.append(neighbor)
	var path: Array[Town] = []
	if not distances.has(to):
		return path
	var step: Town = to
	while step != from:
		path.push_front(step)
		step = previous[step]
	path.push_front(from)
	return path


func path_length(path: Array[Town]) -> float:
	var length: float = 0.0
	for i in range(1, path.size()):
		length += world_distance(path[i - 1], path[i])
	return length


func towns_within_hops(origin: Town, max_hops: int) -> Array[Town]:
	var reached: Array[Town] = [origin]
	var frontier: Array[Town] = [origin]
	for hop in max_hops:
		var next_frontier: Array[Town] = []
		for town in frontier:
			for neighbor in town.connections:
				if not reached.has(neighbor):
					reached.append(neighbor)
					next_frontier.append(neighbor)
		frontier = next_frontier
	reached.erase(origin)
	return reached


func world_distance(from: Town, to: Town) -> float:
	return from.map_position.distance_to(to.map_position) * MAP_TO_WORLD


func to_km(distance: float) -> float:
	return distance * PX_TO_KM


func _clear_network() -> void:
	for town in towns:
		town.connections.clear()
		town.jobs.clear()
	towns.clear()
	stops.clear()
	current_stop = null
	_town_by_city.clear()
	_saved_stops.clear()
	_saved_current_stop = null
	_saved_towns.clear()


func _link(a: Town, b: Town) -> void:
	if a == b:
		return
	if not a.connections.has(b):
		a.connections.append(b)
	if not b.connections.has(a):
		b.connections.append(a)


func _anchor_index() -> int:
	if current_stop:
		return stops.find(current_stop)
	for i in stops.size():
		if stops[i].position_x >= train_x:
			return i
	return stops.size() - 1


func _save_day_state() -> void:
	_saved_train_x = train_x
	_saved_current_stop = current_stop
	_saved_stops = stops.duplicate()
	_saved_towns.clear()
	for town in towns:
		_saved_towns[town] = {
			"jobs": town.jobs.duplicate(),
			"stocked": town.stocked,
			"gambled_day": town.gambled_day,
		}


func _restore_day_state() -> void:
	train_x = _saved_train_x
	current_stop = _saved_current_stop
	stops = _saved_stops.duplicate()
	for town in towns:
		if not _saved_towns.has(town):
			continue
		var saved: Dictionary = _saved_towns[town]
		town.jobs = saved["jobs"].duplicate()
		town.stocked = saved["stocked"]
		town.gambled_day = saved["gambled_day"]
	route_changed.emit()
