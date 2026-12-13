extends Label

func _enter_tree() -> void:
	text = get_parent().name
