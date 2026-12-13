extends Node2D

@export var pole_texture: Texture2D
@export var tree_texture: Texture2D
@export var ground_y: float = 3.0
@export var margin: float = 32.0

@export_group("Poles")
@export var pole_spacing: float = 176.0

@export_group("Wires")
@export var wire_color: Color = Color(0.09, 0.08, 0.1)
@export var wire_sag: float = 7.0
@export var wire_left_anchor: Vector2 = Vector2(2, 7)
@export var wire_right_anchor: Vector2 = Vector2(21, 7)

@export_group("Trees")
@export var tree_spacing: float = 36.0
@export_range(0.0, 1.0) var tree_chance: float = 0.3
@export var tree_seed: int = 0
@export var pole_clearance: float = 20.0

var _rng := RandomNumberGenerator.new()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var viewport: Viewport = get_viewport()
	var visible_local: Rect2 = (
			get_global_transform_with_canvas().affine_inverse() * viewport.get_visible_rect()
	)
	var left: float = visible_local.position.x - margin
	var right: float = visible_local.end.x + margin
	if tree_texture:
		_draw_trees(left, right)
	if pole_texture:
		_draw_poles(left, right)


func _draw_trees(left: float, right: float) -> void:
	var first: int = floori(left / tree_spacing)
	var last: int = ceili(right / tree_spacing)
	for i in range(first, last + 1):
		_rng.seed = hash([tree_seed, i])
		if _rng.randf() >= tree_chance:
			continue
		var x: float = (i + _rng.randf()) * tree_spacing
		if _distance_to_pole(x) < pole_clearance:
			continue
		_draw_standing(tree_texture, x)


func _draw_poles(left: float, right: float) -> void:
	var first: int = floori(left / pole_spacing) - 1
	var last: int = ceili(right / pole_spacing)
	for i in range(first, last + 1):
		_draw_standing(pole_texture, i * pole_spacing)
	for i in range(first, last):
		var start: Vector2 = _pole_origin(i * pole_spacing) + wire_right_anchor
		var end: Vector2 = _pole_origin((i + 1) * pole_spacing) + wire_left_anchor
		_draw_wire(start, end)


func _draw_wire(start: Vector2, end: Vector2) -> void:
	for x in range(int(start.x) + 1, int(end.x)):
		var t: float = (x - start.x) / (end.x - start.x)
		var y: float = lerpf(start.y, end.y, t) + wire_sag * 4.0 * t * (1.0 - t)
		draw_rect(Rect2(x, roundf(y), 1.0, 1.0), wire_color)


func _distance_to_pole(x: float) -> float:
	var half_spacing: float = pole_spacing * 0.5
	return absf(fposmod(x + half_spacing, pole_spacing) - half_spacing)


func _draw_standing(texture: Texture2D, x: float) -> void:
	draw_texture(texture, _origin_for(texture, x))


func _pole_origin(x: float) -> Vector2:
	return _origin_for(pole_texture, x)


func _origin_for(texture: Texture2D, x: float) -> Vector2:
	var size: Vector2 = texture.get_size()
	return Vector2(roundf(x - size.x * 0.5), ground_y - size.y)
