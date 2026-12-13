extends CanvasLayer


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_map"):
		visible = not visible
		get_viewport().set_input_as_handled()
