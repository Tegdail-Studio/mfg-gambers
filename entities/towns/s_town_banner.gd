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
		var stopped: bool = TownManager.current_town == town
		_hint_label.text = "Stopped" if stopped else "Stop here to visit"
	var target: float = 1.0 if town else 0.0
	_root.modulate.a = move_toward(_root.modulate.a, target, FADE_SPEED * delta)


func _physics_process(_delta: float) -> void:
	TownManager.update_train(train.global_position.x, train.velocity.x)


func _town_in_range() -> Town:
	if TownManager.current_town:
		return TownManager.current_town
	var x: float = train.global_position.x
	var next: Town = TownManager.next_town_after(x)
	if absf(next.position_x - x) <= TownManager.STOP_RANGE:
		return next
	return null
