class_name RouteOverlay
extends Node2D

const ROUTE_COLOR := Color(1.0, 0.8, 0.2)
const JOB_COLOR := Color(0.45, 0.9, 0.45)
const HOVER_COLOR := Color(1.0, 1.0, 1.0, 0.8)
const ROUTE_WIDTH: float = 8.0
const RING_WIDTH: float = 4.0
const RING_RADIUS: float = 30.0
const RING_POINTS: int = 32

var hovered: Town


func _draw() -> void:
	var from: Vector2 = TownManager.map_position(TownManager.train_x)
	for stop in TownManager.upcoming_stops():
		draw_line(from, stop.town.map_position, ROUTE_COLOR, ROUTE_WIDTH)
		from = stop.town.map_position
	var destination: Town = TownManager.destination()
	if destination:
		_draw_ring(destination.map_position, RING_RADIUS, ROUTE_COLOR)
	for job in JobManager.active_jobs:
		_draw_ring(job.destination.map_position, RING_RADIUS + RING_WIDTH * 2.0, JOB_COLOR)
	if hovered:
		_draw_ring(hovered.map_position, RING_RADIUS - RING_WIDTH * 2.0, HOVER_COLOR)


func _draw_ring(center: Vector2, radius: float, color: Color) -> void:
	draw_arc(center, radius, 0.0, TAU, RING_POINTS, color, RING_WIDTH)
