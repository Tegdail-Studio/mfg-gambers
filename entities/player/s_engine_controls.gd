extends CanvasLayer

const SPEED_TO_KMH: float = 0.12
const GRADE_LOOKAHEAD: float = 2500.0
const FLAT_GRADE: float = 0.005
const HOT_HEAT: float = 75.0
const CRITICAL_HEAT: float = 90.0
const COOL_COLOR := Color(0.3, 0.75, 0.35)
const WARM_COLOR := Color(0.95, 0.75, 0.2)
const HOT_COLOR := Color(0.95, 0.2, 0.15)

@export var train: Train

var _heat_fill := StyleBoxFlat.new()
var _throttle_fill := StyleBoxFlat.new()
var _flash_time: float = 0.0

@onready var _throttle_slider: VSlider = %ThrottleSlider
@onready var _throttle_label: Label = %ThrottleLabel
@onready var _brake_slider: HSlider = %BrakeSlider
@onready var _brake_label: Label = %BrakeLabel
@onready var _heat_bar: ProgressBar = %HeatBar
@onready var _output_label: Label = %OutputLabel
@onready var _speed_label: Label = %SpeedLabel
@onready var _grade_label: Label = %GradeLabel
@onready var _ahead_label: Label = %AheadLabel
@onready var _conditions_label: Label = %ConditionsLabel
@onready var _damage_label: Label = %DamageLabel
@onready var _warning_label: Label = %WarningLabel
@onready var _day_label: Label = %DayLabel
@onready var _reverse_button: Button = %ReverseButton
@onready var _restart_day_button: Button = %RestartDayButton


func _ready() -> void:
	_throttle_slider.max_value = Train.MAX_THROTTLE
	_throttle_slider.value = train.throttle
	_throttle_slider.value_changed.connect(train.set_throttle)
	_throttle_slider.add_theme_stylebox_override(&"grabber_area", _throttle_fill)
	_throttle_slider.add_theme_stylebox_override(&"grabber_area_highlight", _throttle_fill)
	_heat_bar.add_theme_stylebox_override(&"fill", _heat_fill)
	_brake_slider.max_value = Train.MAX_BRAKE
	_brake_slider.value = train.brake
	_brake_slider.value_changed.connect(train.set_brake)
	train.exploded.connect(_on_train_exploded)
	_reverse_button.pressed.connect(train.toggle_reverse)
	_restart_day_button.hide()
	_restart_day_button.pressed.connect(DayManager.restart_day)
	DayManager.day_restarted.connect(_on_day_restarted.unbind(1))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reverse"):
		train.toggle_reverse()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_flash_time += delta
	_throttle_label.text = "%.1f" % train.throttle
	_throttle_fill.bg_color = _heat_color(train.throttle / Train.MAX_THROTTLE)
	_brake_label.text = "%.1f" % train.brake
	_output_label.text = "Engine %.1f / %d" % [train.engine_output, Train.MAX_THROTTLE]
	_speed_label.text = "%d km/h" % roundi(train.speed() * SPEED_TO_KMH)
	_day_label.text = "Day %d  %s" % [DayManager.day, DayManager.clock_text()]
	_reverse_button.text = "Reverser: %s" % ("REV" if train.reversed else "FWD")
	_reverse_button.disabled = not train.can_reverse()
	_heat_bar.value = train.heat
	_heat_fill.bg_color = _heat_color(train.heat / Train.MAX_HEAT)
	_damage_label.text = "Damage: %d%%" % floori(train.engine_damage / Train.MAX_DAMAGE * 100.0)
	_grade_label.text = "Track: %s" % _describe_grade(train.grade * train.direction())
	var ahead_x: float = train.global_position.x + GRADE_LOOKAHEAD * train.direction()
	var ahead_grade: float = train.grade_at(ahead_x) * train.direction()
	_ahead_label.text = "Ahead: %s" % _describe_grade(ahead_grade)
	_conditions_label.text = "%s, %s" % [
		RegionManager.current_region.display_name,
		WeatherManager.current_weather.display_name,
	]
	_update_warning()


func _update_warning() -> void:
	var warnings: PackedStringArray = []
	if train.is_exploded:
		warnings.append("ENGINE EXPLODED!")
	elif train.heat >= CRITICAL_HEAT:
		warnings.append("OVERHEATING!")
	elif train.heat >= HOT_HEAT:
		warnings.append("ENGINE HOT")
	if train.fighting_brake:
		warnings.append("FIGHTING BRAKES")
	if train.wheel_slipping:
		warnings.append("WHEEL SLIP")
	_warning_label.text = "\n".join(warnings)
	var flash: float = 0.5 + 0.5 * sin(_flash_time * 12.0)
	var is_critical: bool = train.is_exploded or train.heat >= CRITICAL_HEAT
	_warning_label.modulate.a = flash if is_critical else 1.0


func _on_train_exploded() -> void:
	_throttle_slider.set_value_no_signal(train.throttle)
	_throttle_slider.editable = false
	_brake_slider.set_value_no_signal(train.brake)
	_brake_slider.editable = false
	_restart_day_button.show()


func _on_day_restarted() -> void:
	_restart_day_button.hide()
	_throttle_slider.set_value_no_signal(train.throttle)
	_throttle_slider.editable = true
	_brake_slider.set_value_no_signal(train.brake)
	_brake_slider.editable = true


func _heat_color(ratio: float) -> Color:
	if ratio < 0.5:
		return COOL_COLOR.lerp(WARM_COLOR, ratio * 2.0)
	return WARM_COLOR.lerp(HOT_COLOR, (ratio - 0.5) * 2.0)


func _describe_grade(grade: float) -> String:
	if absf(grade) < FLAT_GRADE:
		return "Flat"
	var direction: String = "Uphill" if grade > 0.0 else "Downhill"
	return "%s %.1f%%" % [direction, absf(grade) * 100.0]
