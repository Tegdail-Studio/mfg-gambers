extends CharacterBody2D

@export var acceleration: float = 250.0
@export var deceleration: float = 400.0
@export var lever: Panel

var _target_speed: float = 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(&"drive")


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		_target_speed = 0.0
		lever.rotation_degrees = 135.0

	if Input.is_action_just_pressed("1"):
		_target_speed = 100.0
		lever.rotation_degrees = 155.0

	if Input.is_action_just_pressed("2"):
		_target_speed = 500.0
		lever.rotation_degrees = 180.0

	if Input.is_action_just_pressed("3"):
		_target_speed = 1000.0
		lever.rotation_degrees = 200.0

	var rate: float = acceleration if _target_speed > velocity.x else deceleration
	velocity.x = move_toward(velocity.x, _target_speed, rate * delta)

	move_and_slide()
