extends Node

signal changed

var powerup_pool: Array[Powerup] = [
	preload("res://entities/powerups/res_powerup_lucky_horseshoe.tres"),
	preload("res://entities/powerups/res_powerup_greased_rails.tres"),
	preload("res://entities/powerups/res_powerup_extra_coal.tres"),
	preload("res://entities/powerups/res_powerup_steel_plating.tres"),
	preload("res://entities/powerups/res_powerup_golden_whistle.tres"),
	preload("res://entities/powerups/res_powerup_loaded_dice.tres"),
	preload("res://entities/powerups/res_powerup_sand_box.tres"),
	preload("res://entities/powerups/res_powerup_water_tank.tres"),
	preload("res://entities/powerups/res_powerup_air_brakes.tres"),
]
var debuff_pool: Array[Powerup] = [
	preload("res://entities/powerups/res_debuff_rusty_wheels.tres"),
	preload("res://entities/powerups/res_debuff_leaky_boiler.tres"),
	preload("res://entities/powerups/res_debuff_loose_bolts.tres"),
	preload("res://entities/powerups/res_debuff_black_cat.tres"),
	preload("res://entities/powerups/res_debuff_cursed_caboose.tres"),
	preload("res://entities/powerups/res_debuff_worn_brakes.tres"),
]
var powerups: Array[Powerup] = []
var debuffs: Array[Powerup] = []

var _saved_powerups: Array[Powerup] = []
var _saved_debuffs: Array[Powerup] = []


func _ready() -> void:
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	_save_day_state()


func grant_powerup() -> Powerup:
	var powerup: Powerup = powerup_pool.pick_random()
	powerups.append(powerup)
	changed.emit()
	return powerup


func lose_random_powerup() -> Powerup:
	var powerup: Powerup = powerups.pop_at(randi() % powerups.size())
	changed.emit()
	return powerup


func grant_debuff() -> Powerup:
	var debuff: Powerup = debuff_pool.pick_random()
	debuffs.append(debuff)
	changed.emit()
	return debuff


func multiplier(stat: StringName) -> float:
	var total: float = 1.0
	for effect in powerups + debuffs:
		total *= effect.get(stat)
	return total


func has_effect(flag: StringName) -> bool:
	for effect in powerups + debuffs:
		if effect.get(flag):
			return true
	return false


func _save_day_state() -> void:
	_saved_powerups = powerups.duplicate()
	_saved_debuffs = debuffs.duplicate()


func _restore_day_state() -> void:
	powerups = _saved_powerups.duplicate()
	debuffs = _saved_debuffs.duplicate()
	changed.emit()
