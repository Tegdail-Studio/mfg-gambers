class_name Train
extends CharacterBody2D

signal exploded
signal reversed_changed

const MAX_THROTTLE: float = 11.0
const MAX_BRAKE: float = 10.0
const MAX_DAMAGE: float = 100.0
const MAX_HEAT: float = 100.0
const REVERSE_MAX_SPEED: float = 5.0
const WRECK_COLOR := Color(0.22, 0.19, 0.17)

@export_group("Traction")
@export var max_tractive_accel: float = 185.0
@export var base_adhesion: float = 200.0
@export var slip_grip: float = 0.8
@export var throttle_response: float = 3.0

@export_group("Resistance")
@export var drag: float = 0.15
@export var rolling_resistance: float = 8.0
@export var brake_decel: float = 300.0

@export_group("Cargo")
@export var cargo_mass_factor: float = 0.025

@export_group("Environment")
@export var environment_effects: bool = true

@export_group("Terrain")
@export var gravity_accel: float = 1500.0
@export var hill_length: float = 1600.0
@export var grade_blend_speed: float = 0.02
@export var tilt_scale: float = 4.0

@export_group("Heat")
@export var max_heat_input: float = 20.0
@export var cooling_rate: float = 8.0
@export var uphill_heat_factor: float = 5.0

@export_group("Damage")
@export var fighting_brake_damage_rate: float = 10.0

@export_group("Brake Sparks")
@export var spark_min_speed: float = 150.0
@export var spark_full_speed: float = 700.0

@export_group("Explosion")
@export var shake_strength: float = 3.0
@export var shake_duration: float = 0.8

var throttle: float = 0.0
var engine_output: float = 0.0
var brake: float = 0.0
var engine_damage: float = 0.0
var fighting_brake: bool = false
var heat: float = 0.0
var grade: float = 0.0
var wheel_slipping: bool = false
var is_exploded: bool = false
var reversed: bool = false

var _grade_amplitude: float = 0.0
var _neutral_region := Region.new()
var _neutral_weather := Weather.new()
var _shake_time: float = 0.0
var _saved_x: float = 0.0
var _saved_damage: float = 0.0
var _saved_reversed: bool = false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _brake_sparks: CPUParticles2D = $BrakeSparks
@onready var _explosion: CPUParticles2D = $Explosion
@onready var _debris: CPUParticles2D = $Debris
@onready var _smoke: CPUParticles2D = $Smoke
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	_sprite.play(&"drive")
	_grade_amplitude = RegionManager.current_region.grade_amplitude
	DayManager.day_started.connect(_save_day_state.unbind(1))
	DayManager.day_restarted.connect(_restore_day_state.unbind(1))
	_save_day_state()


func _physics_process(delta: float) -> void:
	engine_output = move_toward(engine_output, throttle, throttle_response * delta)
	_update_grade(delta)
	_update_speed(delta)
	_update_heat(delta)
	_update_damage(delta)
	move_and_slide()
	_keep_on_track()
	_camera.rotation = atan(grade) * tilt_scale
	_sprite.speed_scale = clampf(velocity.x / 400.0, -3.0, 3.0)
	_update_brake_sparks()
	_update_shake(delta)


func set_throttle(value: float) -> void:
	if is_exploded:
		return
	throttle = clampf(value, 0.0, MAX_THROTTLE)


func set_brake(value: float) -> void:
	if is_exploded:
		return
	brake = clampf(value, 0.0, MAX_BRAKE)


func direction() -> float:
	return -1.0 if reversed else 1.0


func speed() -> float:
	return velocity.x * direction()


func can_reverse() -> bool:
	return not is_exploded and absf(velocity.x) <= REVERSE_MAX_SPEED


func toggle_reverse() -> void:
	if not can_reverse():
		return
	reversed = not reversed
	velocity.x = 0.0
	reversed_changed.emit()


func grade_at(x: float) -> float:
	var phase: float = x / hill_length
	return _grade_amplitude * (sin(phase) * 0.65 + sin(phase * 2.7 + 1.3) * 0.35)


func _keep_on_track() -> void:
	var track_x: float = TownManager.clamp_to_track(global_position.x)
	if track_x == global_position.x:
		return
	global_position.x = track_x
	velocity.x = 0.0


func _update_brake_sparks() -> void:
	_brake_sparks.emitting = brake > 0.0 and speed() > spark_min_speed
	var intensity: float = inverse_lerp(spark_min_speed, spark_full_speed, speed())
	intensity *= brake / MAX_BRAKE
	_brake_sparks.speed_scale = lerpf(0.7, 1.4, clampf(intensity, 0.0, 1.0))


func _update_grade(delta: float) -> void:
	var target_amplitude: float = RegionManager.current_region.grade_amplitude
	_grade_amplitude = move_toward(_grade_amplitude, target_amplitude, grade_blend_speed * delta)
	grade = grade_at(global_position.x)


func _update_speed(delta: float) -> void:
	var weather: Weather = _weather()
	var region: Region = _region()
	var adhesion: float = base_adhesion * weather.adhesion_multiplier * region.adhesion_multiplier
	adhesion *= PowerupManager.multiplier(&"adhesion_multiplier")
	var mass: float = 1.0 + JobManager.cargo_weight * cargo_mass_factor
	var traction: float = engine_output / MAX_THROTTLE * max_tractive_accel / mass
	traction *= PowerupManager.multiplier(&"traction_multiplier")
	wheel_slipping = traction > adhesion
	if wheel_slipping:
		traction = adhesion * slip_grip

	var forward_speed: float = speed()
	var drag_multiplier: float = (
			weather.drag_multiplier * PowerupManager.multiplier(&"drag_multiplier")
	)
	var drag_force: float = drag * drag_multiplier * forward_speed
	var rolling_multiplier: float = (
			weather.rolling_resistance_multiplier
			* region.rolling_resistance_multiplier
			* PowerupManager.multiplier(&"rolling_resistance_multiplier")
	)
	var brake_multiplier: float = (
			weather.brake_multiplier * PowerupManager.multiplier(&"brake_multiplier")
	)
	var accel: float = traction - drag_force - gravity_accel * grade * direction()
	if forward_speed > 0.0:
		accel -= rolling_resistance * rolling_multiplier
		accel -= brake_decel * brake / MAX_BRAKE * brake_multiplier / mass
	velocity.x = maxf(forward_speed + accel * delta, 0.0) * direction()


func _update_heat(delta: float) -> void:
	var output_fraction: float = engine_output / MAX_THROTTLE
	var engine_load: float = 1.0 + maxf(grade * direction(), 0.0) * uphill_heat_factor
	var heat_input: float = pow(output_fraction, 3.0) * max_heat_input * engine_load
	heat_input *= PowerupManager.multiplier(&"heat_multiplier")
	var cooling_multiplier: float = (
			_region().cooling_multiplier
			* _weather().cooling_multiplier
			* PowerupManager.multiplier(&"cooling_multiplier")
	)
	var cooling: float = cooling_rate * cooling_multiplier * heat / MAX_HEAT
	heat = clampf(heat + (heat_input - cooling) * delta, 0.0, MAX_HEAT)

	if not is_exploded and heat >= MAX_HEAT:
		_explode()


func _explode() -> void:
	is_exploded = true
	throttle = 0.0
	engine_output = 0.0
	brake = MAX_BRAKE
	_sprite.stop()
	_sprite.modulate = WRECK_COLOR
	_explosion.restart()
	_debris.restart()
	_smoke.emitting = true
	_shake_time = shake_duration
	exploded.emit()


func _save_day_state() -> void:
	_saved_x = global_position.x
	_saved_damage = engine_damage
	_saved_reversed = reversed


func _restore_day_state() -> void:
	global_position.x = _saved_x
	velocity = Vector2.ZERO
	throttle = 0.0
	engine_output = 0.0
	brake = 0.0
	heat = 0.0
	engine_damage = _saved_damage
	reversed = _saved_reversed
	is_exploded = false
	_shake_time = 0.0
	_smoke.emitting = false
	_sprite.modulate = Color.WHITE
	_sprite.play(&"drive")
	reversed_changed.emit()


func _update_shake(delta: float) -> void:
	_shake_time = maxf(_shake_time - delta, 0.0)
	var strength: float = shake_strength * _shake_time / shake_duration
	_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength


func _update_damage(delta: float) -> void:
	fighting_brake = throttle > 0.0 and brake > 0.0
	if not fighting_brake:
		return
	var strain: float = (throttle / MAX_THROTTLE) * (brake / MAX_BRAKE)
	var damage_input: float = fighting_brake_damage_rate * strain * delta
	damage_input *= PowerupManager.multiplier(&"damage_multiplier")
	engine_damage = minf(engine_damage + damage_input, MAX_DAMAGE)


func _region() -> Region:
	return RegionManager.current_region if environment_effects else _neutral_region


func _weather() -> Weather:
	return WeatherManager.current_weather if environment_effects else _neutral_weather
