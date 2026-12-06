class_name SkyLayer
extends Sprite2D

@export var scroll_factor: float = 0.05
@export var autoscroll: float = 0.0
@export var mirror_tiles: bool = true

var _drift: float = 0.0


func _ready() -> void:
	centered = false
	region_enabled = true
	texture_repeat = (
			CanvasItem.TEXTURE_REPEAT_MIRROR if mirror_tiles
			else CanvasItem.TEXTURE_REPEAT_ENABLED
	)
	get_viewport().size_changed.connect(_fit_to_screen)
	_fit_to_screen()


func _process(delta: float) -> void:
	if texture == null:
		return
	var period: float = texture.get_width() * (2.0 if mirror_tiles else 1.0)
	_drift = fposmod(_drift + autoscroll * delta, period)
	var camera: Camera2D = get_viewport().get_camera_2d()
	var camera_x: float = camera.get_screen_center_position().x if camera else 0.0
	region_rect.position.x = fposmod(camera_x * scroll_factor + _drift, period)


func _fit_to_screen() -> void:
	if texture == null:
		return
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	var fit_scale: float = screen_size.y / texture.get_height()
	scale = Vector2(fit_scale, fit_scale)
	region_rect.size = Vector2(ceilf(screen_size.x / fit_scale), texture.get_height())
