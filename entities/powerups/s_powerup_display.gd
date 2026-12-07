extends CanvasLayer

@onready var _label: Label = %StatusLabel


func _ready() -> void:
	PowerupManager.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_label.text = "Powerups: %s\nDebuffs: %s" % [
		_format_list(PowerupManager.powerups),
		_format_list(PowerupManager.debuffs),
	]


func _format_list(items: Array[String]) -> String:
	return "None" if items.is_empty() else ", ".join(items)
