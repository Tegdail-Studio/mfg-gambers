extends RepeatingStrip


func _ready() -> void:
	super()
	RegionManager.region_changed.connect(_on_region_changed)
	_on_region_changed(RegionManager.current_region)


func _on_region_changed(region: Region) -> void:
	texture = region.ground_texture
