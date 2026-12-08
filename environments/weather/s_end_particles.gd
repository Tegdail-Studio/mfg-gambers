extends CanvasLayer
## Attatch this to the root of a weather scene and set a [CPUParticles2D] as the [memeber particle_emitter]
## to make it end smoothly when the weather system switches the weather.

@export var particle_emitter: CPUParticles2D

func end_weather() -> void:
	particle_emitter.emitting = false
	await get_tree().create_timer(particle_emitter.lifetime).timeout
	queue_free()
