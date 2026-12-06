extends Button

func _pressed() -> void:
	DataManager.test_var = Vector2(12332, 23014)
	DataManager.save_game()
