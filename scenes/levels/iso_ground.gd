class_name IsoGround
extends Node2D
## Placeholder isometric floor: an endless checkerboard of 2:1 diamonds.
## The pattern is drawn only once, around the node's origin. To make it look
## endless, the node follows the target (the player) in steps of one pattern
## period, so the jump is invisible and nothing is ever redrawn.
## Will be replaced by a TileMapLayer once there are real tiles.

@export var target: Node2D
## Size of one diamond in pixels (2:1).
@export var tile_size: Vector2i = Vector2i(64, 32)
## How many tiles to draw in each direction around the origin.
@export var radius_tiles: int = 26
@export var color_a: Color = Color("4a5a3a")
@export var color_b: Color = Color("52633f")


var _pattern: ImageTexture


func _ready() -> void:
	# The node jumps a whole period at a time; interpolating that jump would
	# make the floor slide.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# One small texture with one period of the pattern, repeated by the GPU:
	# the whole floor is a single draw call.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_pattern = _build_pattern()


func _process(_delta: float) -> void:
	if target == null:
		return
	# Moving one tile along both iso axes shifts (tile_size.x, 0) or
	# (0, tile_size.y) on screen and lands on a tile of the same color.
	position = target.global_position.snapped(Vector2(tile_size))


func _draw() -> void:
	# Starts at a tile corner so the repeated texture lines up with tile_to_world().
	var extent: Vector2 = Vector2(tile_size) * radius_tiles
	draw_texture_rect(_pattern, Rect2(-extent, extent * 2.0), true)


## One period of the checkerboard: a diamond of color_b in the middle and
## quarter diamonds of color_a in the corners (centers of even tiles).
func _build_pattern() -> ImageTexture:
	var image: Image = Image.create(tile_size.x, tile_size.y, false, Image.FORMAT_RGBA8)
	var half: Vector2 = Vector2(tile_size) / 2.0
	for y: int in tile_size.y:
		for x: int in tile_size.x:
			var inside_center: bool = absf(x + 0.5 - half.x) / half.x + absf(y + 0.5 - half.y) / half.y <= 1.0
			image.set_pixel(x, y, color_b if inside_center else color_a)
	return ImageTexture.create_from_image(image)


func tile_to_world(tile: Vector2i) -> Vector2:
	return Vector2((tile.x - tile.y) * tile_size.x / 2.0, (tile.x + tile.y) * tile_size.y / 2.0)


func world_to_tile(world: Vector2) -> Vector2i:
	var u: float = world.x / (tile_size.x / 2.0)
	var v: float = world.y / (tile_size.y / 2.0)
	return Vector2i(roundi((u + v) / 2.0), roundi((v - u) / 2.0))
