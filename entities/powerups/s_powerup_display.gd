extends CanvasLayer

@onready var _label: Label = %StatusLabel


func _ready() -> void:
	PowerupManager.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_label.text = "Powerups:\n%s\nDebuffs:\n%s" % [
		_format_list(PowerupManager.powerups),
		_format_list(PowerupManager.debuffs),
	]


func _format_list(items: Array[Powerup]) -> String:
	if items.is_empty():
		return "  None"
	var lines: PackedStringArray = []
	for item in items:
		lines.append("  %s: %s" % [item.display_name, item.description])
	return "\n".join(lines)
