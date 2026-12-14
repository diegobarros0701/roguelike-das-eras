class_name ProjectileManager
extends Node2D
## Owns every projectile in flight (stones, later bullets...), the same way
## EnemyManager owns enemies: state in flat arrays, one loop per physics tick,
## all drawn by this single node.
##
## A projectile flies in a straight line until it hits an enemy or runs out of
## range. On a hit it can ricochet: it jumps toward the closest other enemy
## within `ricochet_range`, once per remaining bounce.
##
## Movement runs in physics ticks; drawing interpolates between the last two
## ticks, so projectiles move smoothly on high refresh rate screens.

## Group used by weapons to find the manager.
const GROUP: StringName = &"projectile_manager"
const MAX_PROJECTILES: int = 2000
## Projectiles are drawn this high above their ground point (they fly at
## hand height, while hits are checked at the enemies' feet).
const FLIGHT_HEIGHT: float = 14.0

## How far a ricochet looks for its next enemy (px).
@export var ricochet_range: float = 120.0

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _previous: PackedVector2Array = PackedVector2Array()
var _velocities: PackedVector2Array = PackedVector2Array()
var _range_left: PackedFloat32Array = PackedFloat32Array()
var _damage: PackedFloat32Array = PackedFloat32Array()
var _radius: PackedFloat32Array = PackedFloat32Array()
var _bounces_left: PackedInt32Array = PackedInt32Array()
## Id of the enemy hit last (-1 = none): a ricochet never hits it again at once.
var _last_hit: PackedInt32Array = PackedInt32Array()
var _textures: Array[Texture2D] = []
var _enemies: EnemyManager
## Whether the last frame drew anything (one more redraw clears it).
var _drawn_last_frame: bool = false


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	# This node never moves; its children are drawn with manual interpolation.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_enemies = get_tree().get_first_node_in_group(EnemyManager.GROUP)


## Launches a projectile from a ground point.
func spawn(at: Vector2, velocity: Vector2, max_range: float, damage: float, radius: float,
		bounces: int, texture: Texture2D) -> void:
	if count >= MAX_PROJECTILES:
		return
	_positions.append(at)
	_previous.append(at)
	_velocities.append(velocity)
	_range_left.append(max_range)
	_damage.append(damage)
	_radius.append(radius)
	_bounces_left.append(bounces)
	_last_hit.append(-1)
	_textures.append(texture)
	count += 1


func _physics_process(delta: float) -> void:
	if count == 0:
		return
	var i: int = 0
	while i < count:
		_previous[i] = _positions[i]
		var step: Vector2 = _velocities[i] * delta
		_positions[i] += step
		_range_left[i] -= step.length()
		if _range_left[i] <= 0.0 or not _resolve_hit(i):
			_remove(i)
			continue
		i += 1


func _process(_delta: float) -> void:
	if count > 0 or _drawn_last_frame:
		queue_redraw()


func _draw() -> void:
	_drawn_last_frame = count > 0
	var fraction: float = Engine.get_physics_interpolation_fraction()
	var lift: Vector2 = Vector2(0.0, -FLIGHT_HEIGHT)
	for i: int in count:
		var texture: Texture2D = _textures[i]
		var at: Vector2 = _previous[i].lerp(_positions[i], fraction) + lift
		draw_texture(texture, at - texture.get_size() / 2.0)


## Checks projectile i against the enemies it touches. Returns false when the
## projectile is used up and must be removed.
func _resolve_hit(i: int) -> bool:
	if _enemies == null or _enemies.count == 0:
		return true
	var at: Vector2 = _positions[i]
	var radius: float = _radius[i]
	var hit: int = -1
	var hit_distance: float = INF
	for index: int in _enemies.query_radius(at, radius + _enemies.max_enemy_radius):
		if _enemies.id_of(index) == _last_hit[i]:
			continue
		var reach: float = radius + _enemies.radius_of(index)
		var distance: float = at.distance_squared_to(_enemies.position_of(index))
		if distance <= reach * reach and distance < hit_distance:
			hit_distance = distance
			hit = index
	if hit == -1:
		return true

	# Pick the ricochet target before damaging: damage can remove enemies,
	# which changes the indices.
	var next_target: int = -1
	if _bounces_left[i] > 0:
		next_target = _ricochet_target(at, _enemies.id_of(hit))
	if next_target != -1:
		var to_next: Vector2 = _enemies.position_of(next_target) - at
		_velocities[i] = to_next.normalized() * _velocities[i].length()
		_bounces_left[i] -= 1
		# A ricochet always has enough range to reach its new target.
		_range_left[i] = maxf(_range_left[i], ricochet_range + radius)
		_last_hit[i] = _enemies.id_of(hit)
	_enemies.apply_damage(PackedInt32Array([hit]), _damage[i])
	return next_target != -1


## Closest enemy to `from` within ricochet_range, other than `exclude_id`.
func _ricochet_target(from: Vector2, exclude_id: int) -> int:
	var best: int = -1
	var best_distance: float = ricochet_range * ricochet_range
	for index: int in _enemies.query_radius(from, ricochet_range):
		if _enemies.id_of(index) == exclude_id:
			continue
		var distance: float = from.distance_squared_to(_enemies.position_of(index))
		if distance < best_distance and distance > 0.01:
			best_distance = distance
			best = index
	return best


## Removes projectile i by moving the last one into its slot.
func _remove(index: int) -> void:
	var last: int = count - 1
	_positions[index] = _positions[last]
	_previous[index] = _previous[last]
	_velocities[index] = _velocities[last]
	_range_left[index] = _range_left[last]
	_damage[index] = _damage[last]
	_radius[index] = _radius[last]
	_bounces_left[index] = _bounces_left[last]
	_last_hit[index] = _last_hit[last]
	_textures[index] = _textures[last]
	_positions.resize(last)
	_previous.resize(last)
	_velocities.resize(last)
	_range_left.resize(last)
	_damage.resize(last)
	_radius.resize(last)
	_bounces_left.resize(last)
	_last_hit.resize(last)
	_textures.resize(last)
	count = last
