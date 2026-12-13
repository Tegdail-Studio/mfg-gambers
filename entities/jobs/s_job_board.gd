extends CanvasLayer

const MESSAGE_DURATION: float = 4.0
const URGENT_TIME: float = 20.0
const URGENT_COLOR := Color(1.0, 0.35, 0.25)
const GOOD_COLOR := Color(0.45, 0.9, 0.45)
const BAD_COLOR := Color(1.0, 0.35, 0.25)

@export var train: Train

var _active_labels: Dictionary[Job, Label] = {}
var _message_time: float = 0.0

@onready var _money_label: Label = %MoneyLabel
@onready var _stop_label: Label = %StopLabel
@onready var _cargo_label: Label = %CargoLabel
@onready var _active_list: VBoxContainer = %ActiveList
@onready var _offers_section: VBoxContainer = %OffersSection
@onready var _offers_title: Label = %OffersTitle
@onready var _offers_list: VBoxContainer = %OffersList
@onready var _message_label: Label = %MessageLabel


func _ready() -> void:
	JobManager.changed.connect(_refresh)
	PowerupManager.changed.connect(_refresh)
	JobManager.job_completed.connect(_on_job_completed)
	JobManager.job_failed.connect(_on_job_failed)
	TownManager.arrived.connect(_on_town_changed)
	TownManager.departed.connect(_on_town_changed)
	_message_label.text = ""
	_refresh()


func _process(delta: float) -> void:
	_update_stop()
	for job in _active_labels:
		_active_labels[job].text = _describe_active(job)
		var urgent: bool = job.time_left < URGENT_TIME
		_active_labels[job].modulate = URGENT_COLOR if urgent else Color.WHITE
	_message_time = maxf(_message_time - delta, 0.0)
	_message_label.modulate.a = clampf(_message_time, 0.0, 1.0)


func _refresh() -> void:
	_money_label.text = "$%d" % JobManager.money
	_cargo_label.text = "Cargo %.1f / %d t   Jobs %d / %d" % [
		JobManager.cargo_weight,
		JobManager.MAX_CARGO_WEIGHT,
		JobManager.active_jobs.size(),
		JobManager.MAX_ACTIVE_JOBS,
	]
	_rebuild_active()
	_rebuild_offers()


func _update_stop() -> void:
	_stop_label.text = "%s\n%s" % [_describe_position(), _describe_destination()]


func _describe_position() -> String:
	var town: Town = TownManager.current_town
	if town:
		return "Stopped at %s" % town.display_name
	var x: float = train.global_position.x
	var next: Stop = (
			TownManager.previous_stop_before(x) if train.reversed
			else TownManager.next_stop_after(x)
	)
	if not next:
		return "No stops behind you" if train.reversed else "End of the line"
	return "Next stop: %s in %.2f km" % [
		next.town.display_name,
		TownManager.to_km(absf(next.position_x - x)),
	]


func _describe_destination() -> String:
	var destination: Town = TownManager.destination()
	if not destination:
		return "No destination - press %s to pick one" % _map_key()
	return "Destination: %s" % destination.display_name


func _map_key() -> String:
	for event in InputMap.action_get_events(&"open_map"):
		if event is InputEventKey:
			return event.as_text_physical_keycode()
	return "?"


func _rebuild_active() -> void:
	for child in _active_list.get_children():
		child.queue_free()
	_active_labels.clear()
	if JobManager.active_jobs.is_empty():
		var empty := Label.new()
		empty.text = "No active jobs"
		empty.modulate = Color(1, 1, 1, 0.6)
		_active_list.add_child(empty)
		return
	for job in JobManager.active_jobs:
		var label := Label.new()
		label.text = _describe_active(job)
		_active_list.add_child(label)
		_active_labels[job] = label


func _rebuild_offers() -> void:
	for child in _offers_list.get_children():
		child.queue_free()
	var town: Town = TownManager.current_town
	_offers_section.visible = town != null
	if not town:
		return
	_offers_title.text = "Jobs at %s" % town.display_name
	if town.jobs.is_empty():
		var empty := Label.new()
		empty.text = "No work left here"
		empty.modulate = Color(1, 1, 1, 0.6)
		_offers_list.add_child(empty)
		return
	for job in town.jobs:
		_offers_list.add_child(_make_offer_row(job))


func _make_offer_row(job: Job) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	var label := Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = "%s %.1ft -> %s\n$%d, %s, %.2f km" % [
		job.cargo,
		job.weight,
		job.destination.display_name,
		JobManager.payout(job),
		_format_time(JobManager.allowed_time(job)),
		job.distance_km,
	]
	row.add_child(label)
	var button := Button.new()
	button.text = "Accept"
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not JobManager.can_accept(job)
	button.pressed.connect(JobManager.accept.bind(job))
	row.add_child(button)
	return row


func _describe_active(job: Job) -> String:
	return "%s %.1ft -> %s   $%d   %s" % [
		job.cargo,
		job.weight,
		job.destination.display_name,
		JobManager.payout(job),
		_format_time(job.time_left),
	]


func _show_message(text: String, color: Color) -> void:
	_message_label.text = text
	_message_label.add_theme_color_override(&"font_color", color)
	_message_time = MESSAGE_DURATION


@warning_ignore("integer_division")
func _format_time(seconds: float) -> String:
	var total: int = ceili(seconds)
	return "%d:%02d" % [total / 60, total % 60]


func _on_town_changed(_town: Town) -> void:
	_refresh()


func _on_job_completed(job: Job) -> void:
	_show_message("Delivered %s to %s: +$%d" % [
		job.cargo,
		job.destination.display_name,
		JobManager.payout(job),
	], GOOD_COLOR)


func _on_job_failed(job: Job) -> void:
	_show_message("Missed %s delivery to %s. Fined $%d" % [
		job.cargo,
		job.destination.display_name,
		JobManager.fine(job),
	], BAD_COLOR)
