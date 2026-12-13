extends Button

func _pressed() -> void:
	DataManager.save_game()
	get_tree().quit()
