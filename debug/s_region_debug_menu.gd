extends CanvasLayer

var _button_for_region: Dictionary[Region, Button] = {}

@onready var _buttons: VBoxContainer = %Buttons


func _ready() -> void:
	var group := ButtonGroup.new()
	for region in RegionManager.regions:
		var button := Button.new()
		button.text = region.display_name
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.button_pressed = region == RegionManager.current_region
		button.pressed.connect(RegionManager.set_region.bind(region))
		_buttons.add_child(button)
		_button_for_region[region] = button
	RegionManager.region_changed.connect(_on_region_changed)


func _on_region_changed(region: Region) -> void:
	for button_region in _button_for_region:
		_button_for_region[button_region].set_pressed_no_signal(button_region == region)
