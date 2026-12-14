class_name EnemyManager
extends Node2D
## Owns every active enemy. Enemy state (position, type, health) lives in flat
## arrays here, and all enemies are moved together in one loop: chase the
## target in a straight line, push away from neighbors, deal contact damage.
## Enemies use no physics bodies; "who is near" questions go to a SpatialGrid.
##
## The Enemy nodes are only visuals, kept in a pool and reused.
## Active enemies are always indices 0..count-1 (removal swaps with the last).

## Hard cap on active enemies, whatever the waves ask for.
const MAX_ENEMIES: int = 5000
## The cell of an enemy and the 8 around it.
const NEIGHBOR_CELLS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
]

## Player chased by the enemies.
@export var target: Player
## Scene used to draw one enemy.
@export var enemy_scene: PackedScene
## How strongly overlapping enemies push each other apart (1/s).
@export var separation_strength: float = 8.0
## At most this many overlapping neighbors are considered per enemy and tick.
@export var max_neighbors: int = 6
## Grid cell size in pixels; should be at least twice the largest enemy radius.
@export var grid_cell_size: float = 32.0
## Separation is recomputed for 1 in N enemies per tick (the others reuse
## their last value), to spread the cost.
@export var separation_update_stride: int = 2
## Facing is updated for 1 in N enemies per tick, to spread the cost.
@export var facing_update_stride: int = 4

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _push: PackedVector2Array = PackedVector2Array()
var _health: PackedFloat32Array = PackedFloat32Array()
var _types: Array[EnemyData] = []
var _visuals: Array[Enemy] = []
var _pool: Array[Enemy] = []
var _grid: SpatialGrid
var _tick: int = 0


func _ready() -> void:
	_grid = SpatialGrid.new(grid_cell_size)


## Activates an enemy of the given type at a world position.
func spawn(data: EnemyData, at: Vector2) -> void:
	if count >= MAX_ENEMIES:
		return
	var visual: Enemy = _take_visual()
	visual.activate(data, at)
	_positions.append(at)
	_push.append(Vector2.ZERO)
	_health.append(data.max_health)
	_types.append(data)
	_visuals.append(visual)
	count += 1
	Events.enemy_count_changed.emit(count)


## Removes the enemy at `index` and returns its visual to the pool.
func despawn(index: int) -> void:
	var last: int = count - 1
	var visual: Enemy = _visuals[index]
	visual.deactivate()
	_pool.append(visual)
	_positions[index] = _positions[last]
	_push[index] = _push[last]
	_health[index] = _health[last]
	_types[index] = _types[last]
	_visuals[index] = _visuals[last]
	_positions.resize(last)
	_push.resize(last)
	_health.resize(last)
	_types.resize(last)
	_visuals.resize(last)
	count = last
	Events.enemy_count_changed.emit(count)


## Indices of the enemies within `radius` of `center` (valid until the next tick).
func query_radius(center: Vector2, radius: float) -> PackedInt32Array:
	return _grid.query_radius(_positions, center, radius)


func _physics_process(delta: float) -> void:
	_tick += 1
	if count == 0 or target == null or not target.is_alive():
		return

	_grid.rebuild(_positions, count)
	var target_position: Vector2 = target.global_position
	var target_radius: float = target.data.body_radius
	var contact_damage: int = 0
	var facing_stride: int = maxi(facing_update_stride, 1)
	var separation_stride: int = maxi(separation_update_stride, 1)

	for i: int in count:
		var data: EnemyData = _types[i]
		var position_now: Vector2 = _positions[i]
		var to_target: Vector2 = target_position - position_now
		var distance: float = to_target.length()
		var contact_distance: float = data.body_radius + target_radius

		var velocity: Vector2 = Vector2.ZERO
		if distance > contact_distance:
			velocity = to_target / distance * data.move_speed
		if (i + _tick) % separation_stride == 0:
			_push[i] = _separation(i, position_now, data.body_radius)
		velocity += _push[i] * separation_strength
		position_now += velocity * delta

		# Enemies stop at the player's body instead of walking over it.
		var offset_from_target: Vector2 = position_now - target_position
		var new_distance: float = offset_from_target.length()
		if new_distance < contact_distance and new_distance > 0.001:
			position_now = target_position + offset_from_target / new_distance * contact_distance
		if new_distance <= contact_distance + 1.0:
			contact_damage = maxi(contact_damage, data.contact_damage)

		_positions[i] = position_now
		var visual: Enemy = _visuals[i]
		visual.position = position_now
		if (i + _tick) % facing_stride == 0:
			visual.set_facing(Directions.from_vector(to_target))

	if contact_damage > 0:
		target.take_damage(contact_damage)


## Push away from overlapping neighbors, in pixels of overlap.
func _separation(index: int, at: Vector2, radius: float) -> Vector2:
	var push: Vector2 = Vector2.ZERO
	var found: int = 0
	var cell: Vector2i = _grid.cell_of(at)
	# The search stops after max_neighbors, so it must not always start from
	# the same side: that would push every enemy the same way.
	var first: int = (index + _tick) % NEIGHBOR_CELLS.size()
	for step: int in NEIGHBOR_CELLS.size():
		var offset: Vector2i = NEIGHBOR_CELLS[(first + step) % NEIGHBOR_CELLS.size()]
		var other: int = _grid.heads.get(SpatialGrid.make_key(cell.x + offset.x, cell.y + offset.y), -1)
		while other != -1:
			if other != index:
				var difference: Vector2 = at - _positions[other]
				var min_distance: float = radius + _types[other].body_radius
				var distance_squared: float = difference.length_squared()
				if distance_squared < min_distance * min_distance:
					if distance_squared > 0.0001:
						var distance: float = sqrt(distance_squared)
						push += difference / distance * (min_distance - distance)
					else:
						push += Vector2.from_angle(randf() * TAU)
					found += 1
					if found >= max_neighbors:
						return push
			other = _grid.next_index[other]
	return push


func _take_visual() -> Enemy:
	if not _pool.is_empty():
		return _pool.pop_back()
	var visual: Enemy = enemy_scene.instantiate()
	add_child(visual)
	return visual
