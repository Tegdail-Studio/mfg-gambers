extends MenuManager

func _init() -> void:
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_pause_menu"):
		if visible:
			hide()
			get_tree().paused = DayManager.is_day_over
		else:
			get_tree().paused = true
			show()
