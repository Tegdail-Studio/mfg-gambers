extends MenuManager

func _init() -> void:
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_pause_menu"):
		_on_resume_button_pressed()


func _on_resume_button_pressed() -> void:
	if visible:
			hide()
<<<<<<< Updated upstream
			get_tree().paused = false
=======
			get_tree().paused = DayManager.is_day_over
>>>>>>> Stashed changes
	else:
		get_tree().paused = true
		show()
