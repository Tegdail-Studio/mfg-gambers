extends Node

var data := DataContainer.new()


func _ready() -> void:
	load_game()

func save_game() -> void: ## Saves the game.
	print(data_to_dict(data))
	var file = FileAccess.open("user://save.penis", FileAccess.WRITE)
	data.test_var = Vector2(12, 11)
	file.store_var(data, true)
	file.close()


func load_game() -> void: ## Loads the game.
	var file = FileAccess.open("user://save.penis", FileAccess.READ)
	if file != null:
		data = file.get_var(true)
		file.close()

func data_to_dict(data_container: DataContainer) -> Dictionary:
	var data_property_list: Array = data_container.get_property_list()
	# The first 3 elements are godot shit we don't need to save
	for i in 3:
		data_property_list.remove_at(0)
	
	var data_dictionary: Dictionary[String, Variant]
	
	for current_property in data_property_list:
		data_dictionary[current_property["name"]] = data.get(current_property["name"])
	
	return data_dictionary
