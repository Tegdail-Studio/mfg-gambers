class_name RepeatingStrip
extends Sprite2D

@export var fill_down: bool = false


func _ready() -> void:
	centered = false
	region_enabled = true
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _process(_delta: float) -> void:
	if texture == null:
		return
	var viewport: Viewport = get_viewport()
	var visible_world: Rect2 = (
			viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()
	)
	var tile_width: float = texture.get_width() * global_scale.x
	var first_tile: float = floorf(visible_world.position.x / tile_width) - 1.0
	var tile_count: float = ceilf(visible_world.size.x / tile_width) + 3.0
	global_position.x = first_tile * tile_width

	var row_count: float = 1.0
	if fill_down:
		var tile_height: float = texture.get_height() * global_scale.y
		var depth: float = visible_world.end.y - global_position.y
		row_count = maxf(1.0, ceilf(depth / tile_height))
	region_rect = Rect2(
			0.0, 0.0, tile_count * texture.get_width(), row_count * texture.get_height()
	)
