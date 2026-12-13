extends Node

signal arrived(town: Town)
signal departed(town: Town)

const NAME_POOL: Array[String] = [
	"Dustwater",
	"Copper Gulch",
	"Pinebend",
	"Hollow Rock",
	"Saltmarsh",
	"Redcliff",
	"Ironvale",
	"Brackenford",
	"Lantern Hill",
	"Cinder Flats",
	"Mosswick",
	"Ashgrove",
	"Frostmere",
	"Coyote Bluff",
	"Thistledown",
	"Stillwater",
]
const NAME_SUFFIXES: Array[String] = ["", " Junction", " Crossing", " Springs"]
const FIRST_TOWN_X: float = 0.0
const MIN_SPACING: float = 36000.0
const MAX_SPACING: float = 60000.0
const STOP_RANGE: float = 80.0
const STOP_SPEED: float = 12.0
const PX_TO_KM: float = 0.12 / 3600.0

var world_seed: int = 0
var towns: Array[Town] = []
var current_town: Town
var train_x: float = 0.0

var _names: Array[String] = []
var _saved_train_x: float = 0.0
var _saved_current_town: Town
var _saved_towns: Dictionary[Town, Dictionary] = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	world_seed = randi()
	_rng.seed = world_seed
	_names = NAME_POOL.duplicate()
	for i in _names.size():
		var j: int = _rng.randi_range(i, _names.size() - 1)
		var swap: String = _names[i]
		_names[i] = _names[j]
		_names[j] = swap
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	_save_day_state()


func get_town(index: int) -> Town:
	while towns.size() <= index:
		_create_town()
	return towns[index]


func next_town_after(x: float) -> Town:
	var index: int = 0
	while get_town(index).position_x + STOP_RANGE < x:
		index += 1
	var town: Town = get_town(index)
	if town == current_town:
		return get_town(index + 1)
	return town


func previous_town_before(x: float) -> Town:
	var result: Town = null
	var index: int = 0
	while get_town(index).position_x + STOP_RANGE < x:
		result = get_town(index)
		index += 1
	return result


func towns_between(left: float, right: float) -> Array[Town]:
	var result: Array[Town] = []
	var index: int = 0
	while get_town(index).position_x <= right:
		if get_town(index).position_x >= left:
			result.append(get_town(index))
		index += 1
	return result


func update_train(x: float, speed: float) -> void:
	train_x = x
	if current_town:
		if absf(x - current_town.position_x) > STOP_RANGE:
			var left_town: Town = current_town
			current_town = null
			departed.emit(left_town)
		return
	if speed > STOP_SPEED:
		return
	var town: Town = next_town_after(x)
	if absf(x - town.position_x) <= STOP_RANGE:
		current_town = town
		arrived.emit(town)


func leg_index(x: float) -> int:
	var index: int = 0
	while get_town(index + 1).position_x <= x:
		index += 1
	return index


func leg_progress(x: float) -> float:
	var index: int = leg_index(x)
	var from_x: float = get_town(index).position_x
	var to_x: float = get_town(index + 1).position_x
	return clampf(inverse_lerp(from_x, to_x, x), 0.0, 1.0)


func distance_km(from_x: float, to_x: float) -> float:
	return (to_x - from_x) * PX_TO_KM


func _save_day_state() -> void:
	_saved_train_x = train_x
	_saved_current_town = current_town
	_saved_towns.clear()
	for town in towns:
		_saved_towns[town] = {
			"jobs": town.jobs.duplicate(),
			"stocked": town.stocked,
			"gambled_day": town.gambled_day,
		}


func _restore_day_state() -> void:
	train_x = _saved_train_x
	current_town = _saved_current_town
	for town in towns:
		if _saved_towns.has(town):
			var saved: Dictionary = _saved_towns[town]
			town.jobs = saved["jobs"].duplicate()
			town.stocked = saved["stocked"]
			town.gambled_day = saved["gambled_day"]
		else:
			town.jobs.clear()
			town.stocked = false
			town.gambled_day = 0


func _create_town() -> void:
	var town := Town.new()
	town.index = towns.size()
	town.display_name = _make_name(town.index)
	town.building_seed = hash([world_seed, town.index])
	if towns.is_empty():
		town.position_x = FIRST_TOWN_X
	else:
		town.position_x = towns.back().position_x + _rng.randf_range(MIN_SPACING, MAX_SPACING)
	towns.append(town)


@warning_ignore("integer_division")
func _make_name(index: int) -> String:
	var base: String = _names[index % _names.size()]
	var lap: int = index / _names.size()
	return base + NAME_SUFFIXES[lap % NAME_SUFFIXES.size()]
