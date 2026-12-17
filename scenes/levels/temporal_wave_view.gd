class_name TemporalWaveView
extends Node2D
## Draws the temporal wave: a ring of energy growing from where the player
## came out of the portal (Events.temporal_wave). A bright leading edge in the
## new era's colors, a fainter trail just behind it. Pixel blocks, like the
## other effects. Sits above the characters in the scene tree.

## Pixels of circumference per block of the leading edge.
const EDGE_STEP: float = 2.0
## How far behind the edge the trail runs (px), and its opacity.
const TRAIL_OFFSET: float = 6.25
const TRAIL_ALPHA: float = 0.45
## Colors run around the ring in bands this long (px of circumference).
const BAND_LENGTH: float = 17.5

var _colors: PackedColorArray = PackedColorArray([Color.WHITE])
var _center: Vector2 = Vector2.ZERO
var _radius: float = 0.0
var _running: bool = false


func _ready() -> void:
	# Drawn in world coordinates every frame: no interpolation needed.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Events.era_changed.connect(func(era: EraData) -> void: _colors = era.portal_colors)
	Events.temporal_wave.connect(_on_temporal_wave)
	Events.temporal_wave_finished.connect(_on_temporal_wave_finished)


func _on_temporal_wave(center: Vector2, radius: float) -> void:
	_running = true
	_center = center
	_radius = radius
	queue_redraw()


func _on_temporal_wave_finished() -> void:
	_running = false
	queue_redraw()


func _draw() -> void:
	if not _running or _radius < 1.0 or _colors.is_empty():
		return
	_draw_ring(_radius, Vector2(2.0, 2.0), 1.0)
	if _radius > TRAIL_OFFSET:
		_draw_ring(_radius - TRAIL_OFFSET, Vector2.ONE, TRAIL_ALPHA)


func _draw_ring(radius: float, block: Vector2, alpha: float) -> void:
	var steps: int = maxi(ceili(TAU * radius / EDGE_STEP), 8)
	for i: int in steps:
		var along: float = i * EDGE_STEP
		var color: Color = _colors[floori(along / BAND_LENGTH) % _colors.size()]
		color.a *= alpha
		var point: Vector2 = (_center + Vector2.from_angle(TAU * i / steps) * radius).floor()
		draw_rect(Rect2(point - (block / 2.0).floor(), block), color)
