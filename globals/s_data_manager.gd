extends Node

class DataContainer:
	var test_var: Vector2
	var other_var: String

var data := DataContainer.new()


func _ready() -> void:
	load_game()


func load_game() -> void: ## Loads the game.
	var file = FileAccess.open("user://save.penis", FileAccess.READ)
	print(data.get_property_list())
	if file != null:
		data = file.get_var(true)
		file.close()
		print(data.test_var)
		print(data.other_var)


func save_game() -> void: ## Saves the game.
	var file = FileAccess.open("user://save.penis", FileAccess.WRITE)
	file.store_var(data, true)
	file.close()


func save_data() -> void:
	pass
# use get_property_list() and remove first three elements of the resulting array, then find what values need to be stored
