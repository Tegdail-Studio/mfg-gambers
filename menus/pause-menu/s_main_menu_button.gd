extends Button

@export var main_menu: PackedScene


func _pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_packed(main_menu)
