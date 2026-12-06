extends Button

func _pressed() -> void:
	DataManager.data.test_var = Vector2(12332, 23014)
	DataManager.data.other_var = "awewgm nsiuwgenui swjgue hwaegwkieg4 hawjiegoikmjio huiegw"
	DataManager.save_game()
