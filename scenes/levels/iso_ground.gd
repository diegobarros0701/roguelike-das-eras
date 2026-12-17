class_name IsoGround
extends Node2D
## Placeholder isometric floor: an endless checkerboard of 2:1 diamonds.
## The pattern is drawn only once, around the node's origin. To make it look
## endless, the node follows the target (the player) in steps of one pattern
## period, so the jump is invisible and nothing is ever redrawn.
## Will be replaced by a TileMapLayer once there are real tiles.
## The colors come from the current era (Events.era_changed). During the
## temporal wave the new floor shows only inside the wave's circle, over the
## old one, until the wave covers the screen.

@export var target: Node2D
## Size of one diamond in pixels (2:1).
@export var tile_size: Vector2i = Vector2i(80, 40)
## How many tiles to draw in each direction around the origin.
@export var radius_tiles: int = 32
@export var color_a: Color = Color("4a5a3a")
@export var color_b: Color = Color("52633f")
## Thin line on the tile edges (alpha 0 = none).
@export var line_color: Color = Color(0.0, 0.0, 0.0, 0.0)


## Points of the circle that reveals the new floor during the wave.
const REVEAL_POINTS: int = 96

var _pattern: ImageTexture
## The previous era's floor, drawn outside the wave (null when no wave runs).
var _old_pattern: ImageTexture
var _wave_running: bool = false
var _wave_center: Vector2 = Vector2.ZERO
var _wave_radius: float = 0.0


func _ready() -> void:
	# The node jumps a whole period at a time; interpolating that jump would
	# make the floor slide.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# One small texture with one period of the pattern, repeated by the GPU:
	# the whole floor is a single draw call.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_pattern = _build_pattern()
	Events.era_changed.connect(_on_era_changed)
	Events.temporal_wave.connect(_on_temporal_wave)
	Events.temporal_wave_finished.connect(_on_temporal_wave_finished)


func _on_era_changed(era: EraData) -> void:
	if _wave_running and _old_pattern == null:
		_old_pattern = _pattern
	color_a = era.ground_color_a
	color_b = era.ground_color_b
	line_color = era.ground_line_color
	_pattern = _build_pattern()
	queue_redraw()


func _on_temporal_wave(center: Vector2, radius: float) -> void:
	_wave_running = true
	_wave_center = center
	_wave_radius = radius
	queue_redraw()


func _on_temporal_wave_finished() -> void:
	_wave_running = false
	_old_pattern = null
	queue_redraw()


func _process(_delta: float) -> void:
	if target == null:
		return
	# Moving one tile along both iso axes shifts (tile_size.x, 0) or
	# (0, tile_size.y) on screen and lands on a tile of the same color.
	position = target.global_position.snapped(Vector2(tile_size))


func _draw() -> void:
	# Starts at a tile corner so the repeated texture lines up with tile_to_world().
	var extent: Vector2 = Vector2(tile_size) * radius_tiles
	if _old_pattern == null:
		draw_texture_rect(_pattern, Rect2(-extent, extent * 2.0), true)
		return
	draw_texture_rect(_old_pattern, Rect2(-extent, extent * 2.0), true)
	if _wave_radius < 1.0:
		return
	# The new floor inside the wave: a textured circle whose UVs continue the
	# same repeated pattern (UV 0 at the rect's corner, one unit per period).
	var center: Vector2 = _wave_center - position
	var points: PackedVector2Array = PackedVector2Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var texture_size: Vector2 = Vector2(tile_size)
	for i: int in REVEAL_POINTS:
		var point: Vector2 = center + Vector2.from_angle(TAU * i / REVEAL_POINTS) * _wave_radius
		points.append(point)
		uvs.append((point + extent) / texture_size)
	draw_colored_polygon(points, Color.WHITE, uvs, _pattern)


## One period of the checkerboard: a diamond of color_b in the middle and
## quarter diamonds of color_a in the corners (centers of even tiles).
## With a line color, the diamond edges get a 1 px line, 2 px wide per row
## (the 2:1 slope), blended over the tile colors.
func _build_pattern() -> ImageTexture:
	var image: Image = Image.create(tile_size.x, tile_size.y, false, Image.FORMAT_RGBA8)
	var half: Vector2 = Vector2(tile_size) / 2.0
	var edge_width: float = 2.0 / half.x
	for y: int in tile_size.y:
		for x: int in tile_size.x:
			var distance: float = absf(x + 0.5 - half.x) / half.x + absf(y + 0.5 - half.y) / half.y
			var color: Color = color_b if distance <= 1.0 else color_a
			if line_color.a > 0.0 and absf(distance - 1.0) < edge_width:
				color = color.blend(line_color)
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func tile_to_world(tile: Vector2i) -> Vector2:
	return Vector2((tile.x - tile.y) * tile_size.x / 2.0, (tile.x + tile.y) * tile_size.y / 2.0)


func world_to_tile(world: Vector2) -> Vector2i:
	var u: float = world.x / (tile_size.x / 2.0)
	var v: float = world.y / (tile_size.y / 2.0)
	return Vector2i(roundi((u + v) / 2.0), roundi((v - u) / 2.0))
