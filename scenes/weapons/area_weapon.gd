class_name AreaWeapon
extends Weapon
## Base of the area attacks (the Orbital strike and the next ones): an attack
## that lands on a point fixed in the world and hits every enemy standing in
## a circle on the ground around it, in pulses. One sequence per attack:
## 1. warning (`style.warn_time`): the point is locked and shown on the ground;
## 2. on (the level's `duration`): a pulse of damage every `hit_interval`
##    seconds, the first as it lands, to everyone inside the area;
## 3. off (`style.off_time`): the attack goes out.
## The cooldown counts after the whole sequence, so attacks never overlap.
## The area is the level's `reach` (its radius on the ground).
##
## Subclasses pick the target (_pick_target) and draw: _draw_ground on a
## canvas under the characters (the GroundEffects layer) and _draw_sky on one
## above them. Both canvases use world coordinates.

## Look of the attack (and the length of the warning and the fade).
@export var style: AreaStyle

var _effects: PixelEffects
## Stats of the attack in progress (null = nothing going on).
var _stats: WeaponLevel
## Where the attack lands (ground point) and its radius, fixed per attack.
var _center: Vector2 = Vector2.ZERO
var _radius: float = 30.0
## The point found by _has_target, used by the next _attack.
var _pending: Vector2 = Vector2.ZERO
## Game seconds since the attack started (hits), and the same clock advanced
## every frame (drawing).
var _time: float = 0.0
var _visual: float = 0.0
## When the attack lands and when it goes out (from the start).
var _on_start: float = 0.0
var _on_end: float = 0.0
var _next_pulse: float = 0.0
var _pulse_index: int = 0
var _off_announced: bool = false
var _drawn_last_frame: bool = false
## Whether something lingering was drawn on the last frame (one more redraw
## clears it once it is gone).
var _lingered_last_frame: bool = false
var _ground_canvas: Node2D
var _sky_canvas: Node2D


func _ready() -> void:
	super()
	if style == null:
		push_error("%s has no style" % name)
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	_ground_canvas = Node2D.new()
	_ground_canvas.draw.connect(_on_draw_ground)
	if _effects != null and _effects.ground_layer != null:
		_effects.ground_layer.add_child(_ground_canvas)
	else:
		_ground_canvas.top_level = true
		add_child(_ground_canvas)
	_sky_canvas = Node2D.new()
	_sky_canvas.top_level = true
	_sky_canvas.z_index = 1
	_sky_canvas.draw.connect(_on_draw_sky)
	add_child(_sky_canvas)


func _exit_tree() -> void:
	# The ground canvas lives in another branch of the tree.
	if _ground_canvas != null and _ground_canvas.get_parent() != self:
		_ground_canvas.queue_free()


func _has_target() -> bool:
	if style == null or _stats != null:
		return false
	var target: Variant = _pick_target()
	if not target is Vector2:
		return false
	@warning_ignore("unsafe_cast")
	_pending = target as Vector2
	return true


## Where the next attack lands, or null to wait. By default: a random enemy
## visible on screen, aimed ahead: where it will be at the end of the warning
## (it keeps walking toward the player meanwhile). The point stays fixed
## once chosen. With Weapon.debug_fire_without_enemies and no enemy on
## screen: a random point on screen.
func _pick_target() -> Variant:
	var screen: Rect2 = visible_rect()
	var index: int = enemies.query_random_in_rect(screen)
	if index == -1:
		if not Weapon.debug_fire_without_enemies:
			return null
		var inner: Rect2 = screen.grow(-48.0)
		return Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))
	return enemies.predicted_position(index, style.warn_time)


func _attack(current: WeaponLevel) -> void:
	_stats = current
	_center = _pending.round()
	_radius = current.reach
	_time = 0.0
	_visual = 0.0
	_on_start = style.warn_time
	_on_end = _on_start + current.duration
	_next_pulse = _on_start
	_pulse_index = 0
	_off_announced = false
	_on_warning()
	# The cooldown counts after the whole sequence.
	_cooldown_left += _on_end + style.off_time


func _physics_process(delta: float) -> void:
	super(delta)
	if _stats == null:
		return
	_time += delta
	if _time - delta >= _on_end:
		return
	if not player.can_attack():
		_cut()
		return
	while _time >= _next_pulse and _next_pulse < _on_end:
		if _pulse_index == 0:
			_on_land()
		_pulse(_pulse_index)
		_pulse_index += 1
		_next_pulse += maxf(_stats.hit_interval, 0.02)
	if _time >= _on_end and not _off_announced:
		_off_announced = true
		_on_off()


## The warning starts (the point is already locked).
func _on_warning() -> void:
	pass


## The attack lands (just before its first pulse).
func _on_land() -> void:
	if style.shake_from_level > 0 and level >= style.shake_from_level and style.shake_amount > 0.0:
		Events.screen_shake.emit(style.shake_amount)


## The attack goes out.
func _on_off() -> void:
	pass


## One pulse of damage on everyone inside the area, with sparks.
func _pulse(_index: int) -> void:
	_hit_area(damage_of(_stats))


func _hit_area(damage: float) -> void:
	var hits: PackedInt32Array = enemies.query_ground_circle(_center, _radius)
	if _effects != null:
		# Positions first: indices are invalid after apply_damage.
		for k: int in mini(hits.size(), style.max_sparks_per_hit):
			var at: Vector2 = enemies.position_of(hits[k])
			_effects.emit(style.hit_burst, at, style.hit_height, level, at - _center)
	_on_hits(hits)
	# No push (knockback 0 for the Technology); the death fall goes outward.
	enemies.apply_damage(hits, damage, Vector2.ZERO, data.knockback)


## Called with the enemies a pulse is about to hit (sounds, extra effects).
func _on_hits(_hits: PackedInt32Array) -> void:
	pass


## Ends the attack now (the player can't attack: transition, death...).
func _cut() -> void:
	_on_end = minf(_on_end, _visual)
	_on_start = minf(_on_start, _on_end)
	_off_announced = true


func _process(delta: float) -> void:
	var lingering: bool = _lingering()
	if _stats == null:
		if _drawn_last_frame or lingering or _lingered_last_frame:
			_redraw()
		_lingered_last_frame = lingering
		return
	_lingered_last_frame = lingering
	_visual += delta
	if _visual >= _on_end + style.off_time:
		_on_finished()
		_stats = null
	_redraw()


## The whole sequence is over (subclasses may leave marks on the ground).
func _on_finished() -> void:
	pass


## Whether something is still drawn after the attack (e.g. a mark cooling
## down on the ground).
func _lingering() -> bool:
	return false


func _redraw() -> void:
	_ground_canvas.queue_redraw()
	_sky_canvas.queue_redraw()


func _on_draw_ground() -> void:
	_drawn_last_frame = _stats != null
	_draw_ground(_ground_canvas)


func _on_draw_sky() -> void:
	_draw_sky(_sky_canvas)


## Draws what lies on the ground. Override.
func _draw_ground(_canvas: Node2D) -> void:
	pass


## Draws what is above the characters. Override.
func _draw_sky(_canvas: Node2D) -> void:
	pass


## The part of the world on screen.
func visible_rect() -> Rect2:
	var viewport: Viewport = get_viewport()
	return viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()


## Phase progress helpers, on the drawing clock.
func warning_progress() -> float:
	return clampf(_visual / maxf(_on_start, 0.001), 0.0, 1.0)


func is_on() -> bool:
	return _stats != null and _visual >= _on_start and _visual < _on_end


func off_progress() -> float:
	return clampf((_visual - _on_end) / maxf(style.off_time, 0.001), 0.0, 1.0)


## A 2:1 ellipse of pixels around `center` (the circle on the ground):
## filled row by row, or only its edge.
static func draw_ground_ellipse(canvas: Node2D, center: Vector2, radius: float, color: Color, filled: bool) -> void:
	var up: int = maxi(roundi(radius * 0.5), 1)
	for y: int in range(-up, up + 1):
		var half: int = _ellipse_half(radius, up, y)
		if filled:
			canvas.draw_rect(Rect2(center.x - half, center.y + y, half * 2 + 1, 1), color)
			continue
		# Edge: the part of the row outside its neighbors, so steep sides stay
		# closed; the top and bottom rows are drawn whole.
		var inner: int = mini(_ellipse_half(radius, up, y - 1), _ellipse_half(radius, up, y + 1))
		var run: int = maxi(half - inner, 1)
		canvas.draw_rect(Rect2(center.x - half, center.y + y, run, 1), color)
		canvas.draw_rect(Rect2(center.x + half - run + 1, center.y + y, run, 1), color)


## Ordered dithering pattern (4x4 Bayer): a pixel is drawn where its value
## is below density x 16.
const BAYER: Array[int] = [
	0, 8, 2, 10,
	12, 4, 14, 6,
	3, 11, 1, 9,
	15, 7, 13, 5,
]


## The inside of a 2:1 ellipse as a pattern of single pixels (`density` 0..1
## of them drawn, the ground shows between them; never a smooth blend), only
## outside `inner` (another ellipse, 0 = none). The pattern is fixed to the
## world, so it doesn't crawl when the ellipse grows.
static func draw_ground_ellipse_dithered(canvas: Node2D, center: Vector2, radius: float, color: Color,
		density: float, inner: float = 0.0) -> void:
	var threshold: int = roundi(clampf(density, 0.0, 1.0) * 16.0)
	if threshold <= 0 or radius < 1.0:
		return
	var up: int = maxi(roundi(radius * 0.5), 1)
	var inner_up: int = roundi(inner * 0.5)
	var cx: int = roundi(center.x)
	var cy: int = roundi(center.y)
	for y: int in range(-up, up + 1):
		var half: int = _ellipse_half(radius, up, y)
		var hole: int = _ellipse_half(inner, inner_up, y) if inner >= 1.0 and inner_up > 0 else -1
		var row: int = posmod(cy + y, 4) * 4
		for x: int in range(-half, half + 1):
			if absi(x) <= hole:
				continue
			if BAYER[row + posmod(cx + x, 4)] < threshold:
				canvas.draw_rect(Rect2(cx + x, cy + y, 1, 1), color)


## Half width (px) of the row `y` of a 2:1 ellipse; -1 outside it.
static func _ellipse_half(radius: float, up: int, y: int) -> int:
	if absi(y) > up:
		return -1
	var t: float = float(y) / up
	return roundi(maxf(radius, 1.0) * sqrt(maxf(1.0 - t * t, 0.0)))


## The edge of a 2:1 ellipse in dashes (`dash` pixels on, `gap` off), whose
## dashes crawl along it with `offset`.
static func draw_dashed_ellipse(canvas: Node2D, center: Vector2, radius: float, dash: int, gap: int, offset: int, color: Color) -> void:
	var across: float = maxf(radius, 1.0)
	var up: float = maxf(radius * 0.5, 1.0)
	var steps: int = maxi(ceili(TAU * across), 8)
	var period: int = maxi(dash + gap, 1)
	var last: Vector2i = Vector2i(1 << 30, 0)
	var walked: int = 0
	for k: int in steps:
		var angle: float = TAU * k / steps
		var point: Vector2i = Vector2i(roundi(center.x + cos(angle) * across), roundi(center.y + sin(angle) * up))
		if point == last:
			continue
		last = point
		walked += 1
		if (walked + offset) % period < dash:
			canvas.draw_rect(Rect2(point, Vector2.ONE), color)


## Opacity in steps (never smooth) for a fade going from 1 to 0.
static func stepped(alpha: float, steps: int) -> float:
	var count: int = maxi(steps, 1)
	return ceilf(clampf(alpha, 0.0, 1.0) * count) / count
