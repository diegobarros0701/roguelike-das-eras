class_name EnemyManager
extends Node2D
## Owns every active enemy. Enemy state (position, type, health) lives in flat
## arrays here, and all enemies are moved together in one loop: chase the
## target in a straight line, push away from neighbors, deal contact damage.
## Enemies use no physics bodies; "who is near" questions go to a SpatialGrid.
##
## The Enemy nodes are only visuals, kept in a pool and reused.
## Active enemies are always indices 0..count-1 (removal swaps with the last).

## Group used by weapons to find the manager.
const GROUP: StringName = &"enemy_manager"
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
## Look of hits, knockback, lunges and damage numbers.
@export var feedback: CombatFeedback
## How the horde spreads out (personal space, blocked enemies going around).
@export var crowd: CrowdRules
## Grid cell size in pixels; grows on its own to twice the largest
## crowd_radius among the enemies spawned, so the 3x3 search finds every
## neighbor.
@export var grid_cell_size: float = 40.0
## Largest body radius among enemy types, used to widen area queries.
@export var max_enemy_radius: float = 20.0
## Facing is updated for 1 in N enemies per tick, to spread the cost.
@export var facing_update_stride: int = 4

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _push: PackedVector2Array = PackedVector2Array()
## Way around of each enemy whose way to the player is taken: -1..1 (side
## and strength of the step; 0 = wait), NAN = free. Updated with the push.
var _detour: PackedFloat32Array = PackedFloat32Array()
## Knockback velocity of each enemy (px/s); fades every tick.
var _knock: PackedVector2Array = PackedVector2Array()
var _health: PackedFloat32Array = PackedFloat32Array()
var _types: Array[EnemyData] = []
## crowd_radius of each enemy's type, copied here so the neighbor search
## doesn't read a Resource per neighbor.
var _crowd_radii: PackedFloat32Array = PackedFloat32Array()
## Unique id of each active enemy. Indices change when enemies are removed;
## ids don't, so systems that must remember an enemy (e.g. "already hit by
## this stone") keep its id.
var _ids: PackedInt32Array = PackedInt32Array()
var _next_id: int = 0
var _visuals: Array[Enemy] = []
## Visuals still playing their death (already out of the arrays).
var _dying: Array[Enemy] = []
var _pool: Array[Enemy] = []
var _grid: SpatialGrid
var _effects: PixelEffects
var _tick: int = 0
## Zone enemies can't enter (the portal's protection); radius 0 = none.
var _repel_center: Vector2 = Vector2.ZERO
var _repel_radius: float = 0.0
## Extra particles of enemies dissolved by the temporal wave: the new era's.
var _wave_burst: ParticleBurst
## Speed (px/s) at which enemies already inside the zone are pushed out.
@export var repel_push_speed: float = 300.0


func _enter_tree() -> void:
	# In _enter_tree (not _ready) so weapons can find the manager in their own
	# _ready: every node of a scene enters the tree before any of them is ready.
	add_to_group(GROUP)


func _ready() -> void:
	_grid = SpatialGrid.new(grid_cell_size)
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	Events.portal_opened.connect(set_repel_zone.unbind(1))
	Events.portal_closed.connect(set_repel_zone.bind(Vector2.ZERO, 0.0))
	Events.era_changed.connect(func(era: EraData) -> void: _wave_burst = era.wave_particles)
	Events.temporal_wave.connect(_on_temporal_wave)
	Events.temporal_wave_finished.connect(_on_temporal_wave_finished)
	if feedback == null:
		push_error("EnemyManager has no CombatFeedback")
	if crowd == null:
		push_error("EnemyManager has no CrowdRules")


## Enemies the wave reached dissolve (backwards: removal moves the last
## enemy into the freed slot).
func _on_temporal_wave(center: Vector2, radius: float) -> void:
	var reach_squared: float = radius * radius
	for i: int in range(count - 1, -1, -1):
		if _positions[i].distance_squared_to(center) <= reach_squared:
			dissolve(i)


## The wave covered the screen: the enemies it didn't reach are off screen,
## so they just disappear.
func _on_temporal_wave_finished() -> void:
	for i: int in range(count - 1, -1, -1):
		despawn(i)


## Enemies can't enter the circle; those already inside are pushed out.
## Radius 0 removes the zone.
func set_repel_zone(center: Vector2, radius: float) -> void:
	_repel_center = center
	_repel_radius = maxf(radius, 0.0)


## Activates an enemy of the given type at a world position.
func spawn(data: EnemyData, at: Vector2) -> void:
	if count >= MAX_ENEMIES:
		return
	if data.crowd_radius * 2.0 > _grid.cell_size:
		_grid.cell_size = data.crowd_radius * 2.0
	var visual: Enemy = _take_visual()
	visual.activate(data, at)
	_positions.append(at)
	_push.append(Vector2.ZERO)
	_detour.append(NAN)
	_knock.append(Vector2.ZERO)
	_health.append(data.max_health)
	_types.append(data)
	_crowd_radii.append(data.crowd_radius)
	_ids.append(_next_id)
	_next_id += 1
	_visuals.append(visual)
	count += 1
	Events.enemy_count_changed.emit(count)


## Removes the enemy at `index` and returns its visual to the pool at once.
func despawn(index: int) -> void:
	var visual: Enemy = _visuals[index]
	visual.deactivate()
	_pool.append(visual)
	_remove(index)


## Third way to remove an enemy (besides kill and despawn): it comes apart in
## particles at once, without dropping XP (the temporal wave).
func dissolve(index: int) -> void:
	var visual: Enemy = _visuals[index]
	visual.dissolve(_wave_burst)
	_pool.append(visual)
	_remove(index)


## Removes the enemy at `index` from the game at once (no more damage, hits
## or grid presence); its visual plays the death and returns to the pool
## when it ends (see _on_death_finished).
func kill(index: int, direction: Vector2) -> void:
	var visual: Enemy = _visuals[index]
	Events.enemy_killed.emit(_positions[index], _types[index])
	_remove(index)
	visual.die(direction)
	_dying.append(visual)


## Visuals of the living enemies (index = enemy index). Read only.
func visuals() -> Array[Enemy]:
	return _visuals


## Visuals still playing their death. Read only.
func dying_visuals() -> Array[Enemy]:
	return _dying


## Removes the enemy at `index` from the arrays, moving the last one into its slot.
func _remove(index: int) -> void:
	var last: int = count - 1
	_positions[index] = _positions[last]
	_push[index] = _push[last]
	_detour[index] = _detour[last]
	_knock[index] = _knock[last]
	_health[index] = _health[last]
	_types[index] = _types[last]
	_crowd_radii[index] = _crowd_radii[last]
	_ids[index] = _ids[last]
	_visuals[index] = _visuals[last]
	_positions.resize(last)
	_push.resize(last)
	_detour.resize(last)
	_knock.resize(last)
	_health.resize(last)
	_types.resize(last)
	_crowd_radii.resize(last)
	_ids.resize(last)
	_visuals.resize(last)
	count = last
	Events.enemy_count_changed.emit(count)


## Whether any enemy stands inside `rect` (its position, the feet).
func any_in_rect(rect: Rect2) -> bool:
	for index: int in _grid.query_rect(rect):
		if index < count and rect.has_point(_positions[index]):
			return true
	return false


## Indices of the enemies whose position is within `radius` of `center`.
## Indices are valid until enemies are damaged, spawned or the next tick.
func query_radius(center: Vector2, radius: float) -> PackedInt32Array:
	return _filter_valid(_grid.query_radius(_positions, center, radius))


## Indices of the enemies whose body touches the segment from `from` to `to`
## widened by `half_width`, sorted from the closest to `from` to the farthest.
func query_line(from: Vector2, to: Vector2, half_width: float) -> PackedInt32Array:
	var margin: float = half_width + max_enemy_radius
	var bounds: Rect2 = Rect2(from, Vector2.ZERO).expand(to).grow(margin)
	var candidates: PackedInt32Array = _grid.query_rect(bounds)
	var segment: Vector2 = to - from
	var length_squared: float = maxf(segment.length_squared(), 0.0001)
	var hits: Array[Vector2] = []  # x = position along the segment (0..1), y = index
	for index: int in candidates:
		if index >= count:
			continue
		var point: Vector2 = _positions[index]
		var along: float = clampf((point - from).dot(segment) / length_squared, 0.0, 1.0)
		var reach: float = half_width + _types[index].body_radius
		if point.distance_squared_to(from + segment * along) <= reach * reach:
			hits.append(Vector2(along, index))
	hits.sort()
	var result: PackedInt32Array = PackedInt32Array()
	for hit: Vector2 in hits:
		result.append(int(hit.y))
	return result


## Indices of the enemies standing inside a circle on the ground. The camera
## is isometric, so the circle looks like a 2:1 ellipse on screen (`radius`
## across, half of it up and down); an enemy counts when its body touches it.
func query_ground_circle(center: Vector2, radius: float) -> PackedInt32Array:
	var margin: float = max_enemy_radius
	var bounds: Rect2 = Rect2(center - Vector2(radius, radius * 0.5), Vector2(radius * 2.0, radius)).grow(margin)
	var result: PackedInt32Array = PackedInt32Array()
	for index: int in _grid.query_rect(bounds):
		if index >= count:
			continue
		var body: float = _types[index].body_radius
		var offset: Vector2 = _positions[index] - center
		var across: float = radius + body
		var up: float = radius * 0.5 + body * 0.5
		if (offset.x * offset.x) / (across * across) + (offset.y * offset.y) / (up * up) <= 1.0:
			result.append(index)
	return result


## Index of a random enemy standing inside `rect` (e.g. the visible screen),
## or -1 when there is none.
func query_random_in_rect(rect: Rect2) -> int:
	var inside: PackedInt32Array = PackedInt32Array()
	for index: int in _grid.query_rect(rect):
		if index < count and rect.has_point(_positions[index]):
			inside.append(index)
	return inside[randi() % inside.size()] if not inside.is_empty() else -1


## Index of the enemy closest to `center` within `max_radius`, or -1.
## Searches growing circles, so a close enemy is found without scanning far.
func query_nearest(center: Vector2, max_radius: float) -> int:
	var radius: float = minf(64.0, max_radius)
	while true:
		var best: int = -1
		var best_distance: float = INF
		for index: int in query_radius(center, radius):
			var distance: float = center.distance_squared_to(_positions[index])
			if distance < best_distance:
				best_distance = distance
				best = index
		if best != -1 or radius >= max_radius:
			return best
		radius = minf(radius * 2.0, max_radius)
	return -1


## Where the enemy at `index` will be in `seconds` if it keeps walking toward
## the player at its speed (it stops at the player's body), for attacks that
## land later and aim ahead.
func predicted_position(index: int, seconds: float) -> Vector2:
	var position_now: Vector2 = _positions[index]
	if target == null:
		return position_now
	var data: EnemyData = _types[index]
	var to_target: Vector2 = target.global_position - position_now
	var distance: float = to_target.length()
	var room: float = distance - data.body_radius - target.data.body_radius
	if room <= 0.0 or distance < 0.001:
		return position_now
	return position_now + to_target / distance * minf(data.move_speed * maxf(seconds, 0.0), room)


func position_of(index: int) -> Vector2:
	return _positions[index]


## Body radius of the enemy at `index`.
func radius_of(index: int) -> float:
	return _types[index].body_radius


## Stable id of the enemy at `index` (see _ids).
func id_of(index: int) -> int:
	return _ids[index]


## Damages the enemies at the given indices. `direction` is where the hit is
## going (for the knockback and the death fall); `knockback` is the weapon's
## push in px. Enemies whose health runs out are killed (Events.enemy_killed
## is emitted for each one). Indices from earlier queries are invalid after
## this call.
func apply_damage(indices: PackedInt32Array, amount: float, direction: Vector2 = Vector2.ZERO,
		knockback: float = 0.0) -> void:
	var dead: PackedInt32Array = PackedInt32Array()
	var push: Vector2 = Vector2.ZERO
	if knockback > 0.0 and not direction.is_zero_approx():
		# A push of v0 fading at rate k travels v0 / k pixels in total.
		push = direction.normalized() * knockback * feedback.knockback_decay
	var numbers: bool = GameSettings.damage_numbers and _effects != null
	for index: int in indices:
		if index >= count:
			continue
		_health[index] -= amount
		if numbers:
			_effects.show_number(_positions[index], feedback.damage_number_height, roundi(amount), feedback)
		if _health[index] <= 0.0:
			dead.append(index)
		else:
			_visuals[index].hit()
			_knock[index] += push * (1.0 - _types[index].knockback_resistance)
	if dead.is_empty():
		return
	# Remove from the highest index down: each removal moves the last enemy
	# into the freed slot, and that enemy is never one still to be removed.
	dead.sort()
	for k: int in range(dead.size() - 1, -1, -1):
		kill(dead[k], direction)
	_grid.rebuild(_positions, count)


func _physics_process(delta: float) -> void:
	_tick += 1
	# Rebuilt even with no enemies, so queries never see removed ones.
	_grid.rebuild(_positions, count)
	if count == 0 or target == null or not target.is_alive():
		return

	var target_position: Vector2 = target.global_position
	var target_radius: float = target.data.body_radius
	var contact_damage: int = 0
	var attacker: int = -1
	var knock_fade: float = exp(-feedback.knockback_decay * delta)
	var facing_stride: int = maxi(facing_update_stride, 1)
	var separation_stride: int = maxi(crowd.separation_update_stride, 1)
	var cone_cos: float = cos(deg_to_rad(crowd.blocked_cone_degrees))
	var max_push: float = crowd.max_push_speed
	var repel: bool = _repel_radius > 0.0

	for i: int in count:
		var data: EnemyData = _types[i]
		var position_now: Vector2 = _positions[i]
		var to_target: Vector2 = target_position - position_now
		var distance: float = to_target.length()
		var contact_distance: float = data.body_radius + target_radius

		var heading: Vector2 = to_target / distance if distance > 0.001 else Vector2.ZERO
		if (i + _tick) % separation_stride == 0:
			_separation(i, position_now, data.crowd_radius, heading, cone_cos)
		var velocity: Vector2 = Vector2.ZERO
		if distance > contact_distance:
			var side: float = _detour[i]
			if is_nan(side):
				velocity = heading * data.move_speed
			else:
				# The way is taken: slow down and step around instead of pushing.
				velocity = (heading * crowd.blocked_speed_scale
						+ Vector2(-heading.y, heading.x) * side * crowd.sidestep_speed_scale) * data.move_speed
		var push: Vector2 = _push[i] * crowd.separation_strength
		if max_push > 0.0 and push.length_squared() > max_push * max_push:
			push = push.normalized() * max_push
		velocity += push
		var knock: Vector2 = _knock[i]
		if knock != Vector2.ZERO:
			velocity += knock
			knock *= knock_fade
			_knock[i] = knock if knock.length_squared() > 1.0 else Vector2.ZERO
		if repel:
			velocity = _repel(position_now, velocity, data.body_radius)
		position_now += velocity * delta

		# Enemies stop at the player's body instead of walking over it.
		var offset_from_target: Vector2 = position_now - target_position
		var new_distance: float = offset_from_target.length()
		if new_distance < contact_distance and new_distance > 0.001:
			position_now = target_position + offset_from_target / new_distance * contact_distance
		if new_distance <= contact_distance + 1.0 and data.contact_damage > contact_damage:
			contact_damage = data.contact_damage
			attacker = i

		_positions[i] = position_now
		var visual: Enemy = _visuals[i]
		visual.ground_previous = visual.position
		visual.position = position_now
		if (i + _tick) % facing_stride == 0:
			visual.set_facing(Directions.from_vector(to_target))

	if contact_damage > 0 and target.take_damage(contact_damage):
		# The enemy that dealt the hit lunges at the player: shows where it came from.
		_visuals[attacker].lunge(target_position - _positions[attacker])


## Velocity of an enemy near the protection zone. Outside, the part of its
## velocity that would take it into the zone is removed (it slides along the
## edge). Inside (the zone opened on top of it), it is pushed straight out.
func _repel(at: Vector2, velocity: Vector2, radius: float) -> Vector2:
	var from_center: Vector2 = at - _repel_center
	var distance: float = from_center.length()
	var edge: float = _repel_radius + radius
	if distance >= edge + 2.0:
		return velocity
	var outward: Vector2 = from_center / distance if distance > 0.001 else Vector2.from_angle(randf() * TAU)
	if distance < edge - 1.0:
		return outward * repel_push_speed
	var inward_speed: float = velocity.dot(outward)
	return velocity - outward * inward_speed if inward_speed < 0.0 else velocity


## Updates the push away from the neighbors inside the personal space of the
## enemy at `index` (pixels of overlap) and whether its way toward the player
## (`heading`) is taken. Personal spaces are 2:1 ellipses on the ground:
## distances are measured with the vertical axis doubled.
func _separation(index: int, at: Vector2, radius: float, heading: Vector2, cone_cos: float) -> void:
	var push: Vector2 = Vector2.ZERO
	var found: int = 0
	var blockers: int = 0
	# Which side the neighbors in the way lean to (the detour takes the other):
	# sum of the sines of their angles to the heading.
	var lean: float = 0.0
	# Hot loop (every enemy, every other tick): the grid and the arrays are
	# read through locals, and cells by index (see SpatialGrid).
	var grid: SpatialGrid = _grid
	var heads: PackedInt32Array = grid.heads
	var next: PackedInt32Array = grid.next_index
	var positions: PackedVector2Array = _positions
	var radii: PackedFloat32Array = _crowd_radii
	var width: int = grid.width
	var height: int = grid.height
	var cell_x: int = floori(at.x / grid.cell_size) - grid.origin_x
	var cell_y: int = floori(at.y / grid.cell_size) - grid.origin_y
	# The search stops after max_neighbors, so it must not always start from
	# the same side: that would push every enemy the same way.
	var cells: int = NEIGHBOR_CELLS.size()
	var first: int = (index + _tick) % cells
	var limit: int = maxi(crowd.max_neighbors, 1)
	for step: int in cells:
		var offset: Vector2i = NEIGHBOR_CELLS[(first + step) % cells]
		var x: int = cell_x + offset.x
		var y: int = cell_y + offset.y
		if x < 0 or y < 0 or x >= width or y >= height:
			continue
		var other: int = heads[y * width + x]
		while other != -1 and found < limit:
			if other != index:
				var difference: Vector2 = at - positions[other]
				var squashed: Vector2 = Vector2(difference.x, difference.y * 2.0)
				var min_distance: float = radius + radii[other]
				var distance_squared: float = squashed.length_squared()
				if distance_squared < min_distance * min_distance:
					if distance_squared > 0.0001:
						var distance: float = sqrt(distance_squared)
						# Overlap measured on the ellipse, pushed as is: halving the
						# vertical push would let the horde squeeze twice as much
						# up and down.
						push += squashed / distance * (min_distance - distance)
						var to_other: Vector2 = -difference / difference.length()
						if to_other.dot(heading) >= cone_cos:
							blockers += 1
							lean += heading.cross(to_other)
					else:
						push += Vector2.from_angle(randf() * TAU)
					found += 1
			other = next[other]
		if found >= limit:
			break
	_push[index] = push
	# Blocked: step away from the side the blockers lean to, as much as they
	# lean (one straight ahead, or one on each side: just wait). NAN = free.
	_detour[index] = -clampf(lean / blockers * 2.0, -1.0, 1.0) if blockers > 0 else NAN


func _filter_valid(indices: PackedInt32Array) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	for index: int in indices:
		if index < count:
			result.append(index)
	return result


func _take_visual() -> Enemy:
	if not _pool.is_empty():
		return _pool.pop_back()
	var visual: Enemy = enemy_scene.instantiate()
	visual.feedback = feedback
	visual.effects = _effects
	visual.death_finished.connect(_on_death_finished)
	add_child(visual)
	return visual


func _on_death_finished(visual: Enemy) -> void:
	_dying.erase(visual)
	_pool.append(visual)
