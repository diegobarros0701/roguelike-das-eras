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


func _ready() -> void:
	# The node jumps a whole period at a time; interpolating that jump would
	# make the floor slide.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(_delta: float) -> void:
	if target == null:
		return
	# Moving one tile along both iso axes shifts (tile_size.x, 0) or
	# (0, tile_size.y) on screen and lands on a tile of the same color.
	position = target.global_position.snapped(Vector2(tile_size))


func _draw() -> void:
	var half: Vector2 = Vector2(tile_size) / 2.0
	for tile_x: int in range(-radius_tiles, radius_tiles + 1):
		for tile_y: int in range(-radius_tiles, radius_tiles + 1):
			var center: Vector2 = tile_to_world(Vector2i(tile_x, tile_y))
			var diamond: PackedVector2Array = PackedVector2Array([
				center + Vector2(0.0, -half.y),
				center + Vector2(half.x, 0.0),
				center + Vector2(0.0, half.y),
				center + Vector2(-half.x, 0.0),
			])
			var color: Color = color_a if (tile_x + tile_y) % 2 == 0 else color_b
			draw_colored_polygon(diamond, color)


func tile_to_world(tile: Vector2i) -> Vector2:
	return Vector2((tile.x - tile.y) * tile_size.x / 2.0, (tile.x + tile.y) * tile_size.y / 2.0)


func world_to_tile(world: Vector2) -> Vector2i:
	var u: float = world.x / (tile_size.x / 2.0)
	var v: float = world.y / (tile_size.y / 2.0)
	return Vector2i(roundi((u + v) / 2.0), roundi((v - u) / 2.0))
