class_name SpatialGrid
extends RefCounted
## Uniform grid that answers "which items are near this point" without looking
## at every item. Rebuilt from scratch every physics tick.
##
## Storage is a linked list per cell, kept in flat arrays to avoid allocations:
## `heads[cell_key]` is the first item index in the cell, and `next_index[i]`
## is the next item in the same cell as item i (-1 ends the list).

var cell_size: float
var heads: Dictionary[int, int] = {}
var next_index: PackedInt32Array = PackedInt32Array()


func _init(size: float) -> void:
	cell_size = size


static func make_key(cell_x: int, cell_y: int) -> int:
	return (cell_x << 32) ^ (cell_y & 0xFFFFFFFF)


func cell_of(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / cell_size), floori(point.y / cell_size))


## Puts the first `count` positions in the grid. Item i is positions[i].
func rebuild(positions: PackedVector2Array, count: int) -> void:
	heads.clear()
	if next_index.size() < count:
		next_index.resize(count)
	for i: int in count:
		var cell: Vector2i = cell_of(positions[i])
		var key: int = make_key(cell.x, cell.y)
		next_index[i] = heads.get(key, -1)
		heads[key] = i


## Indices of the items in the cells that overlap `rect` (no distance test:
## the caller filters them by its own shape).
func query_rect(rect: Rect2) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	var min_cell: Vector2i = cell_of(rect.position)
	var max_cell: Vector2i = cell_of(rect.end)
	for cell_y: int in range(min_cell.y, max_cell.y + 1):
		for cell_x: int in range(min_cell.x, max_cell.x + 1):
			var i: int = heads.get(make_key(cell_x, cell_y), -1)
			while i != -1:
				result.append(i)
				i = next_index[i]
	return result


## Indices of the items within `radius` of `center`. Items removed since the
## last rebuild (index past the end of `positions`) are skipped.
func query_radius(positions: PackedVector2Array, center: Vector2, radius: float) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	var radius_squared: float = radius * radius
	var min_cell: Vector2i = cell_of(center - Vector2(radius, radius))
	var max_cell: Vector2i = cell_of(center + Vector2(radius, radius))
	for cell_y: int in range(min_cell.y, max_cell.y + 1):
		for cell_x: int in range(min_cell.x, max_cell.x + 1):
			var i: int = heads.get(make_key(cell_x, cell_y), -1)
			while i != -1:
				if i < positions.size() and center.distance_squared_to(positions[i]) <= radius_squared:
					result.append(i)
				i = next_index[i]
	return result
