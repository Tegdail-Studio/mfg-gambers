extends Node2D


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("Save"):
		print(node)
		print(node.save())

# DataManager object that has all save data necessary and has the save and load functions
