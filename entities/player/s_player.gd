extends CharacterBody2D

@export var Lever: Panel

func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("ui_accept"):
		velocity.x = 0
		Lever.rotation_degrees = 135

	if Input.is_action_just_pressed("1"):
		velocity.x = 100
		Lever.rotation_degrees = 155

	if Input.is_action_just_pressed("2"):
		velocity.x = 500
		Lever.rotation_degrees = 180

	if Input.is_action_just_pressed("3"):
		velocity.x = 1000
		Lever.rotation_degrees = 200

	move_and_slide()
