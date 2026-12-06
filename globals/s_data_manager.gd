extends Node

var test_var

func save_game() -> void: ## Saves the game.
	var file = FileAccess.open("user://save.penis", FileAccess.WRITE)
	
	file.store_var(test_var)
