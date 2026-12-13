extends CanvasLayer

const FADE_IN_TIME: float = 0.6
const HOLD_TIME: float = 2.5
const FADE_OUT_TIME: float = 1.2
const START_SCALE: float = 1.4

var _tween: Tween

@onready var _root: Control = %Root
@onready var _day_label: Label = %DayLabel
@onready var _subtitle_label: Label = %SubtitleLabel


func _ready() -> void:
	_root.modulate.a = 0.0
	DayManager.day_started.connect(_on_day_started)
	DayManager.day_restarted.connect(_on_day_restarted)
	_announce(DayManager.day, "All aboard")


func _announce(day: int, subtitle: String) -> void:
	_day_label.text = "Day %d" % day
	_subtitle_label.text = subtitle
	_root.scale = Vector2.ONE * START_SCALE
	_root.modulate.a = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.set_parallel()
	_tween.tween_property(_root, ^"modulate:a", 1.0, FADE_IN_TIME)
	_tween.tween_property(_root, ^"scale", Vector2.ONE, FADE_IN_TIME).set_trans(
			Tween.TRANS_BACK
	).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_interval(HOLD_TIME)
	_tween.chain().tween_property(_root, ^"modulate:a", 0.0, FADE_OUT_TIME)


func _on_day_started(day: int) -> void:
	_announce(day, "The tables are open again")


func _on_day_restarted(day: int) -> void:
	_announce(day, "Take two")
