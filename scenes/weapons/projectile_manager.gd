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
## Hits are checked at the ground point. The look comes from a ProjectileStyle:
## the projectile is drawn above its ground point on a light arc of height,
## spinning, with its shadow on `ground_layer`, a trail, and impact effects
## sent to PixelEffects. None of that changes the gameplay.
##
## Movement runs in physics ticks; drawing interpolates between the last two
## ticks, so projectiles move smoothly on high refresh rate screens.

## Group used by weapons to find the manager.
const GROUP: StringName = &"projectile_manager"
const MAX_PROJECTILES: int = 2000

## How far a ricochet looks for its next enemy (px).
@export var ricochet_range: float = 120.0
## Node drawn under the characters (shadows). Placed before World in the scene.
@export var ground_layer: Node2D

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _previous: PackedVector2Array = PackedVector2Array()
var _velocities: PackedVector2Array = PackedVector2Array()
var _range_left: PackedFloat32Array = PackedFloat32Array()
var _damage: PackedFloat32Array = PackedFloat32Array()
var _knockback: PackedFloat32Array = PackedFloat32Array()
var _radius: PackedFloat32Array = PackedFloat32Array()
var _bounces_left: PackedInt32Array = PackedInt32Array()
## Id of the enemy hit last (-1 = none): a ricochet never hits it again at once.
var _last_hit: PackedInt32Array = PackedInt32Array()
var _styles: Array[ProjectileStyle] = []
var _levels: PackedInt32Array = PackedInt32Array()
var _ricochets_done: PackedInt32Array = PackedInt32Array()
## Seconds since launch (drives the spin).
var _ages: PackedFloat32Array = PackedFloat32Array()
## Drawn height above the ground point, now and at the previous tick.
var _heights: PackedFloat32Array = PackedFloat32Array()
var _previous_heights: PackedFloat32Array = PackedFloat32Array()
## Current flight segment (the throw, then each ricochet hop): its length,
## how much of it was flown, its arc height and the height it started at.
var _segment_length: PackedFloat32Array = PackedFloat32Array()
var _segment_flown: PackedFloat32Array = PackedFloat32Array()
var _segment_arc: PackedFloat32Array = PackedFloat32Array()
var _segment_start_height: PackedFloat32Array = PackedFloat32Array()
## Distance left until the next trail particle.
var _trail_left: PackedFloat32Array = PackedFloat32Array()

var _enemies: EnemyManager
var _effects: PixelEffects
var _time: float = 0.0
## Whether the last frame drew anything (one more redraw clears it).
var _drawn_last_frame: bool = false


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	# This node never moves; its drawing is interpolated by hand.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_enemies = get_tree().get_first_node_in_group(EnemyManager.GROUP)
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	if ground_layer != null:
		ground_layer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		ground_layer.draw.connect(_draw_shadows)


## Launches a projectile from a ground point. `knockback` is the push of each
## hit (px); `level` only changes the look.
func spawn(at: Vector2, velocity: Vector2, max_range: float, damage: float, knockback: float,
		radius: float, bounces: int, style: ProjectileStyle, level: int) -> void:
	if count >= MAX_PROJECTILES or style == null:
		return
	_positions.append(at)
	_previous.append(at)
	_velocities.append(velocity)
	_range_left.append(max_range)
	_damage.append(damage)
	_knockback.append(knockback)
	_radius.append(radius)
	_bounces_left.append(bounces)
	_last_hit.append(-1)
	_styles.append(style)
	_levels.append(level)
	_ricochets_done.append(0)
	_ages.append(0.0)
	_heights.append(style.launch_height)
	_previous_heights.append(style.launch_height)
	_segment_length.append(maxf(max_range, 1.0))
	_segment_flown.append(0.0)
	_segment_arc.append(style.arc_height)
	_segment_start_height.append(style.launch_height)
	_trail_left.append(style.trail_spacing)
	count += 1


func _physics_process(delta: float) -> void:
	if count == 0:
		return
	var i: int = 0
	while i < count:
		_previous[i] = _positions[i]
		_previous_heights[i] = _heights[i]
		var step: Vector2 = _velocities[i] * delta
		var step_length: float = step.length()
		_positions[i] += step
		_range_left[i] -= step_length
		_ages[i] += delta
		_segment_flown[i] += step_length
		_heights[i] = _height_of(i)
		_emit_trail(i, step, step_length)
		if _range_left[i] <= 0.0:
			# Out of range: the stone falls apart where it is.
			_break_apart(i, _velocities[i].normalized(), false)
			_remove(i)
			continue
		if not _resolve_hit(i):
			_remove(i)
			continue
		i += 1


func _process(delta: float) -> void:
	_time += delta
	if count > 0 or _drawn_last_frame:
		queue_redraw()
		if ground_layer != null:
			ground_layer.queue_redraw()


func _draw() -> void:
	_drawn_last_frame = count > 0
	var fraction: float = Engine.get_physics_interpolation_fraction()
	for i: int in count:
		var style: ProjectileStyle = _styles[i]
		var level: int = _levels[i]
		var height: float = lerpf(_previous_heights[i], _heights[i], fraction)
		var at: Vector2 = _previous[i].lerp(_positions[i], fraction) - Vector2(0.0, height)
		var texture: Texture2D = style.frame(level, _ages[i])
		var corner: Vector2 = (at - texture.get_size() / 2.0).floor()
		if level >= style.glow_from_level:
			# Pulse in two hard steps rather than a smooth fade.
			var strong: bool = sin(_time * TAU * style.glow_pulse_speed) > 0.0
			draw_texture(style.glow_frame(level, _ages[i]), corner, Color(1.0, 1.0, 1.0, 0.9 if strong else 0.5))
		draw_texture(texture, corner)


## Shadows on the ground, under the characters: a small flat pixel ellipse
## that shrinks while the projectile is higher.
func _draw_shadows() -> void:
	var fraction: float = Engine.get_physics_interpolation_fraction()
	for i: int in count:
		var style: ProjectileStyle = _styles[i]
		var height: float = lerpf(_previous_heights[i], _heights[i], fraction)
		var extra: float = maxf(height - style.flight_height, 0.0)
		var width: int = maxi(style.size_at(_levels[i]) + 1 - int(extra / 4.0), 2)
		var ground: Vector2 = _previous[i].lerp(_positions[i], fraction).floor()
		var left: float = ground.x - floorf(width / 2.0)
		ground_layer.draw_rect(Rect2(left, ground.y, width, 1.0), style.shadow_color)
		if width > 3:
			ground_layer.draw_rect(Rect2(left + 1.0, ground.y - 1.0, width - 2, 1.0), style.shadow_color)
			ground_layer.draw_rect(Rect2(left + 1.0, ground.y + 1.0, width - 2, 1.0), style.shadow_color)


## Height on the current segment: from its start height down to the flight
## height, plus a parabola peaking at the middle.
func _height_of(i: int) -> float:
	var style: ProjectileStyle = _styles[i]
	var progress: float = clampf(_segment_flown[i] / _segment_length[i], 0.0, 1.0)
	var base: float = lerpf(_segment_start_height[i], style.flight_height, progress)
	return base + _segment_arc[i] * 4.0 * progress * (1.0 - progress)


func _emit_trail(i: int, step: Vector2, step_length: float) -> void:
	var style: ProjectileStyle = _styles[i]
	if _effects == null or style.trail == null or style.trail_spacing <= 0.0 or step_length <= 0.0:
		return
	_trail_left[i] -= step_length
	var color: Color = style.trail_color(_ricochets_done[i])
	var direction: Vector2 = step / step_length
	while _trail_left[i] <= 0.0:
		# Spread the particles along the step, not all at its end.
		var behind: float = -_trail_left[i]
		_effects.emit(style.trail, _positions[i] - direction * behind, _heights[i], _levels[i], -direction, color)
		_trail_left[i] += style.trail_spacing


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

	var style: ProjectileStyle = _styles[i]
	var direction: Vector2 = _velocities[i].normalized()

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
		_ricochet_effects(i, direction, to_next.length())
	else:
		_break_apart(i, direction, true)
	_enemies.apply_damage(PackedInt32Array([hit]), _damage[i], direction, _knockback[i])
	return next_target != -1


## Sparks and a little dust at the hit, then a new hop toward the next enemy;
## the trail gets one step hotter.
func _ricochet_effects(i: int, direction: Vector2, hop_length: float) -> void:
	var style: ProjectileStyle = _styles[i]
	if _effects != null:
		_effects.emit(style.sparks, _positions[i], _heights[i], _levels[i], -direction)
		_effects.emit(style.ricochet_dust, _positions[i], _heights[i] * 0.5, _levels[i])
	_ricochets_done[i] += 1
	_segment_start_height[i] = _heights[i]
	_segment_length[i] = maxf(hop_length, 1.0)
	_segment_flown[i] = 0.0
	_segment_arc[i] = style.bounce_arc_height


## The stone shatters: fragments and a dust cloud; at high levels also a
## ground crack and a small screen shake (only when it hit something).
func _break_apart(i: int, direction: Vector2, on_enemy: bool) -> void:
	if _effects == null:
		return
	var style: ProjectileStyle = _styles[i]
	var level: int = _levels[i]
	var at: Vector2 = _positions[i]
	_effects.emit(style.fragments, at, _heights[i], level, direction)
	_effects.emit(style.dust, at, _heights[i] * 0.5, level)
	if not on_enemy:
		return
	if level >= style.crack_from_level:
		_effects.add_crack(at, style.crack_length, style.crack_color, style.crack_lifetime)
	if level >= style.shake_from_level and style.shake_amount > 0.0:
		Events.screen_shake.emit(style.shake_amount)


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
	_knockback[index] = _knockback[last]
	_radius[index] = _radius[last]
	_bounces_left[index] = _bounces_left[last]
	_last_hit[index] = _last_hit[last]
	_styles[index] = _styles[last]
	_levels[index] = _levels[last]
	_ricochets_done[index] = _ricochets_done[last]
	_ages[index] = _ages[last]
	_heights[index] = _heights[last]
	_previous_heights[index] = _previous_heights[last]
	_segment_length[index] = _segment_length[last]
	_segment_flown[index] = _segment_flown[last]
	_segment_arc[index] = _segment_arc[last]
	_segment_start_height[index] = _segment_start_height[last]
	_trail_left[index] = _trail_left[last]
	_positions.resize(last)
	_previous.resize(last)
	_velocities.resize(last)
	_range_left.resize(last)
	_damage.resize(last)
	_knockback.resize(last)
	_radius.resize(last)
	_bounces_left.resize(last)
	_last_hit.resize(last)
	_styles.resize(last)
	_levels.resize(last)
	_ricochets_done.resize(last)
	_ages.resize(last)
	_heights.resize(last)
	_previous_heights.resize(last)
	_segment_length.resize(last)
	_segment_flown.resize(last)
	_segment_arc.resize(last)
	_segment_start_height.resize(last)
	_trail_left.resize(last)
	count = last
