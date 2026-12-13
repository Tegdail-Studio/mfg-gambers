extends CanvasLayer

const FADE_SPEED: float = 4.0

@export var train: Train

@onready var _root: Control = %Root
@onready var _name_label: Label = %NameLabel
@onready var _hint_label: Label = %HintLabel


func _ready() -> void:
	_root.modulate.a = 0.0


func _process(delta: float) -> void:
	var town: Town = _town_in_range()
	if town:
		_name_label.text = town.display_name
		_hint_label.text = _hint_for(town)
	var target: float = 1.0 if town else 0.0
	_root.modulate.a = move_toward(_root.modulate.a, target, FADE_SPEED * delta)


func _physics_process(_delta: float) -> void:
	TownManager.update_train(train.global_position.x, train.speed())


func _hint_for(town: Town) -> String:
	if TownManager.current_town != town:
		return "Stop here to visit"
	if town.gambled_today():
		return "Stopped - Tables reopen tomorrow"
	return "Stopped - Press %s to gamble" % _gamble_key()


func _gamble_key() -> String:
	for event in InputMap.action_get_events(&"gamble"):
		if event is InputEventKey:
			return event.as_text_physical_keycode()
	return "?"


func _town_in_range() -> Town:
	if TownManager.current_town:
		return TownManager.current_town
	var x: float = train.global_position.x
	var next: Stop = TownManager.next_stop_after(x)
	if next and absf(next.position_x - x) <= TownManager.STOP_RANGE:
		return next.town
	return null
