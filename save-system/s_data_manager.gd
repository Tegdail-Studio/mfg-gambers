extends Node
## Manages saving.
##
## Nodes' [method save] function will be called when the game is saved if they are in the save group.

var data := DataContainer.new()


func _init() -> void:
	load_game()


func save_game() -> void: ## Saves the game.
	var file := FileAccess.open("user://save.penis", FileAccess.WRITE)
	for node in get_tree().get_nodes_in_group("save"):
		if node.has_method("save"):
			node.call("save")
		else:
			push_warning("%s has no save function but is in the save group." % node.name)
	file.store_var(data_to_dict(data))
	file.close()


func load_game() -> void: ## Loads the game.
	var file := FileAccess.open("user://save.penis", FileAccess.READ)
	if file != null:
		data = data_from_dict(file.get_var())
		file.close()


func data_to_dict(data_container: DataContainer) -> Dictionary: ## Encodes a compatible [DataContainer] returning a [Dictionary].
	var data_property_list: Array = data_container.get_property_list()
	# The first 3 elements are godot shit we don't need to save
	for i in 3:
		data_property_list.remove_at(0)
	
	var data_dictionary: Dictionary[String, Variant]
	
	for current_property in data_property_list:
		data_dictionary[current_property["name"]] = data.get(current_property["name"])
	
	return data_dictionary


func data_from_dict(data_dictionary: Dictionary) -> DataContainer: ## Decodes a compatible [Dictionary] returning a [DataContainer].
	var parsed_data := DataContainer.new()
	
	for current_data in data_dictionary:
		parsed_data.set(current_data, data_dictionary[current_data])
	
	return parsed_data
