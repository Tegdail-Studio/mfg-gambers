extends Node

signal changed

const POWERUP_POOL: Array[String] = [
	# All placeholders
	"Lucky Horseshoe",
	"Greased Rails",
	"Extra Coal",
	"Steel Plating",
	"Golden Whistle",
	"Loaded Dice",
]
const DEBUFF_POOL: Array[String] = [
	# All placeholders
	"Rusty Wheels",
	"Leaky Boiler",
	"Loose Bolts",
	"Black Cat",
	"Cursed Caboose",
]

var powerups: Array[String] = []
var debuffs: Array[String] = []


func grant_powerup() -> String:
	var powerup: String = POWERUP_POOL.pick_random()
	powerups.append(powerup)
	changed.emit()
	return powerup


func lose_random_powerup() -> String:
	var powerup: String = powerups.pop_at(randi() % powerups.size())
	changed.emit()
	return powerup


func grant_debuff() -> String:
	var debuff: String = DEBUFF_POOL.pick_random()
	debuffs.append(debuff)
	changed.emit()
	return debuff
