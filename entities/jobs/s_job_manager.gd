extends Node

signal changed
signal job_completed(job: Job)
signal job_failed(job: Job)

const CARGO_TYPES: Array[Dictionary] = [
	{"name": "Coal", "min_weight": 8.0, "max_weight": 14.0, "pay_per_km": 30.0},
	{"name": "Lumber", "min_weight": 6.0, "max_weight": 12.0, "pay_per_km": 34.0},
	{"name": "Grain", "min_weight": 5.0, "max_weight": 10.0, "pay_per_km": 32.0},
	{"name": "Cattle", "min_weight": 7.0, "max_weight": 11.0, "pay_per_km": 45.0},
	{"name": "Mail", "min_weight": 1.0, "max_weight": 2.0, "pay_per_km": 50.0},
	{"name": "Passengers", "min_weight": 2.0, "max_weight": 5.0, "pay_per_km": 60.0},
	{"name": "Dynamite", "min_weight": 3.0, "max_weight": 6.0, "pay_per_km": 90.0},
]
const MAX_ACTIVE_JOBS: int = 3
const MAX_CARGO_WEIGHT: float = 25.0
const OFFERS_PER_TOWN: int = 4
const MAX_HOPS: int = 3
const PLANNING_SPEED: float = 450.0
const TIME_SLACK: float = 1.4
const BASE_TIME: float = 30.0
const FAILURE_FINE: float = 0.25

var money: int = 0
var active_jobs: Array[Job] = []
var cargo_weight: float = 0.0

var _saved_money: int = 0
var _saved_jobs: Dictionary[Job, float] = {}


func _ready() -> void:
	TownManager.arrived.connect(_on_town_arrived)
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	_save_day_state()


func _process(delta: float) -> void:
	if active_jobs.is_empty():
		return
	var expired: Array[Job] = []
	for job in active_jobs:
		job.time_left = maxf(job.time_left - delta, 0.0)
		if job.time_left <= 0.0:
			expired.append(job)
	for job in expired:
		_fail(job)


func can_accept(job: Job) -> bool:
	return active_jobs.size() < MAX_ACTIVE_JOBS and cargo_weight + job.weight <= MAX_CARGO_WEIGHT


func accept(job: Job) -> bool:
	var town: Town = TownManager.current_town
	if not can_accept(job) or not town or not town.jobs.has(job):
		return false
	town.jobs.erase(job)
	job.time_left = allowed_time(job)
	active_jobs.append(job)
	_refresh_weight()
	changed.emit()
	return true


func payout(job: Job) -> int:
	return roundi(job.reward * PowerupManager.multiplier(&"reward_multiplier"))


func fine(job: Job) -> int:
	return roundi(job.reward * FAILURE_FINE * PowerupManager.multiplier(&"fine_multiplier"))


func allowed_time(job: Job) -> float:
	return job.time_limit * PowerupManager.multiplier(&"time_limit_multiplier")


func _on_town_arrived(town: Town) -> void:
	var delivered: Array[Job] = []
	for job in active_jobs:
		if job.destination == town:
			delivered.append(job)
	for job in delivered:
		_complete(job)
	if not town.stocked:
		town.stocked = true
		for i in OFFERS_PER_TOWN:
			var job: Job = _create_job(town)
			if job:
				town.jobs.append(job)
	changed.emit()


func _complete(job: Job) -> void:
	active_jobs.erase(job)
	money += payout(job)
	_refresh_weight()
	job_completed.emit(job)
	changed.emit()


func _fail(job: Job) -> void:
	active_jobs.erase(job)
	money = maxi(money - fine(job), 0)
	_refresh_weight()
	job_failed.emit(job)
	changed.emit()


func _save_day_state() -> void:
	_saved_money = money
	_saved_jobs.clear()
	for job in active_jobs:
		_saved_jobs[job] = job.time_left


func _restore_day_state() -> void:
	money = _saved_money
	active_jobs.clear()
	for job in _saved_jobs:
		job.time_left = _saved_jobs[job]
		active_jobs.append(job)
	_refresh_weight()
	changed.emit()


func _refresh_weight() -> void:
	cargo_weight = 0.0
	for job in active_jobs:
		cargo_weight += job.weight


func _create_job(origin: Town) -> Job:
	var destinations: Array[Town] = TownManager.towns_within_hops(origin, MAX_HOPS)
	if destinations.is_empty():
		return null
	var cargo: Dictionary = CARGO_TYPES.pick_random()
	var job := Job.new()
	job.cargo = cargo["name"]
	job.destination = destinations.pick_random()
	job.weight = snappedf(randf_range(cargo["min_weight"], cargo["max_weight"]), 0.5)
	var distance: float = TownManager.path_length(TownManager.find_path(origin, job.destination))
	job.distance_km = TownManager.to_km(distance)
	job.reward = roundi(job.distance_km * cargo["pay_per_km"] * (1.0 + job.weight * 0.1))
	job.time_limit = BASE_TIME + distance / PLANNING_SPEED * TIME_SLACK
	return job
