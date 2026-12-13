extends CanvasLayer

@onready var _clock_label: Label = %ClockLabel
@onready var _day_over_panel: PanelContainer = %DayOverPanel
@onready var _day_over_label: Label = %DayOverLabel
@onready var _next_day_button: Button = %NextDayButton


func _ready() -> void:
	_day_over_panel.hide()
	_next_day_button.pressed.connect(DayManager.next_day)
	DayManager.day_ended.connect(_on_day_ended)
	DayManager.day_started.connect(_on_day_resumed.unbind(1))
	DayManager.day_restarted.connect(_on_day_resumed.unbind(1))


func _process(_delta: float) -> void:
	_clock_label.text = DayManager.clock_text()


func _on_day_ended(day: int) -> void:
	_day_over_label.text = "Day %d is over" % day
	_day_over_panel.show()


func _on_day_resumed() -> void:
	_day_over_panel.hide()
