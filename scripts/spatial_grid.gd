class_name SpatialGrid
extends RefCounted
## Uniform grid that answers "which items are near this point" without looking
## at every item. Rebuilt from scratch every physics tick.
##
## Storage is a linked list per cell, kept in flat arrays to avoid allocations:
## `heads[slot]` is the first item index in the cell, and `next_index[i]` is
## the next item in the same cell as item i (-1 ends the list). The cells are
## a dense block covering the items' bounds at the last rebuild (a slot is
## `(cell_y - origin_y) * width + (cell_x - origin_x)`), read by index instead
## of hashed, which is what makes the crowd's neighbor search cheap.

## Most cells the block spans on each axis. Items farther out are kept in the
## edge cells (still found: the callers check the real distance).
const MAX_SPAN: int = 256

var cell_size: float
var heads: PackedInt32Array = PackedInt32Array()
var next_index: PackedInt32Array = PackedInt32Array()
## First cell of the block and its size in cells.
var origin_x: int = 0
var origin_y: int = 0
var width: int = 0
var height: int = 0


func _init(size: float) -> void:
	cell_size = size


func cell_of(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / cell_size), floori(point.y / cell_size))


## First item of a cell (-1 when empty or outside the block).
func head_at(cell_x: int, cell_y: int) -> int:
	var x: int = cell_x - origin_x
	var y: int = cell_y - origin_y
	if x < 0 or y < 0 or x >= width or y >= height:
		return -1
	return heads[y * width + x]


## Puts the first `count` positions in the grid. Item i is positions[i].
func rebuild(positions: PackedVector2Array, count: int) -> void:
	if next_index.size() < count:
		next_index.resize(count)
	if count == 0:
		width = 0
		height = 0
		return
	var low: Vector2 = positions[0]
	var high: Vector2 = low
	for i: int in range(1, count):
		var point: Vector2 = positions[i]
		low = low.min(point)
		high = high.max(point)
	var low_cell: Vector2i = cell_of(low)
	var high_cell: Vector2i = cell_of(high)
	width = mini(high_cell.x - low_cell.x + 1, MAX_SPAN)
	height = mini(high_cell.y - low_cell.y + 1, MAX_SPAN)
	# Centered on the items when they spread past the limit.
	@warning_ignore("integer_division")
	origin_x = low_cell.x if high_cell.x - low_cell.x < MAX_SPAN else (low_cell.x + high_cell.x - MAX_SPAN) / 2
	@warning_ignore("integer_division")
	origin_y = low_cell.y if high_cell.y - low_cell.y < MAX_SPAN else (low_cell.y + high_cell.y - MAX_SPAN) / 2
	var size: int = width * height
	if heads.size() < size:
		heads.resize(size)
	heads.fill(-1)
	var last_x: int = width - 1
	var last_y: int = height - 1
	for i: int in count:
		var point: Vector2 = positions[i]
		var x: int = clampi(floori(point.x / cell_size) - origin_x, 0, last_x)
		var y: int = clampi(floori(point.y / cell_size) - origin_y, 0, last_y)
		var slot: int = y * width + x
		next_index[i] = heads[slot]
		heads[slot] = i


## Indices of the items in the cells that overlap `rect` (no distance test:
## the caller filters them by its own shape).
func query_rect(rect: Rect2) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	if width == 0:
		return result
	var min_cell: Vector2i = cell_of(rect.position)
	var max_cell: Vector2i = cell_of(rect.end)
	if _outside(min_cell, max_cell):
		return result
	var x0: int = clampi(min_cell.x - origin_x, 0, width - 1)
	var x1: int = clampi(max_cell.x - origin_x, 0, width - 1)
	var y0: int = clampi(min_cell.y - origin_y, 0, height - 1)
	var y1: int = clampi(max_cell.y - origin_y, 0, height - 1)
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			var i: int = heads[y * width + x]
			while i != -1:
				result.append(i)
				i = next_index[i]
	return result


## Indices of the items within `radius` of `center`. Items removed since the
## last rebuild (index past the end of `positions`) are skipped.
func query_radius(positions: PackedVector2Array, center: Vector2, radius: float) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	if width == 0:
		return result
	var radius_squared: float = radius * radius
	var min_cell: Vector2i = cell_of(center - Vector2(radius, radius))
	var max_cell: Vector2i = cell_of(center + Vector2(radius, radius))
	if _outside(min_cell, max_cell):
		return result
	var x0: int = clampi(min_cell.x - origin_x, 0, width - 1)
	var x1: int = clampi(max_cell.x - origin_x, 0, width - 1)
	var y0: int = clampi(min_cell.y - origin_y, 0, height - 1)
	var y1: int = clampi(max_cell.y - origin_y, 0, height - 1)
	var size: int = positions.size()
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			var i: int = heads[y * width + x]
			while i != -1:
				if i < size and center.distance_squared_to(positions[i]) <= radius_squared:
					result.append(i)
				i = next_index[i]
	return result


## Whether the cells from `min_cell` to `max_cell` miss the block entirely.
func _outside(min_cell: Vector2i, max_cell: Vector2i) -> bool:
	return max_cell.x < origin_x or max_cell.y < origin_y \
			or min_cell.x >= origin_x + width or min_cell.y >= origin_y + height
