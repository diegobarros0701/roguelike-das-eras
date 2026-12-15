class_name Laser
extends Weapon
## Laser: a short shot of a beam in a straight line that goes through every
## enemy on it. Each attack conjures an emitter beside the player, on the side
## of the shot (abilities are "echoes of time", never held in her hand), and
## runs one sequence (times in `style`, firing time in the level):
## 1. appear: the emitter is assembled in horizontal lines;
## 2. charge: the aim is locked (read once, as for every ability); the core
##    lights up in steps and a dashed line shows where the beam will go;
## 3. fire: the beam is on for the level's `duration`, hitting every enemy on
##    the line in pulses every `hit_interval` seconds (the first as it comes
##    out). Variation "lightning": the beam is a zigzag drawn anew every few
##    frames, and on every pulse short branches jump toward enemies near it
##    (only visual: the damage stays on the line);
## 4. off: the zigzag breaks into pieces that vanish in steps; the emitter is
##    taken apart in lines.
## The cooldown counts after the whole sequence, so shots never overlap. The
## emitter and the beam stay where the shot started, fixed in the world, while
## the player keeps moving. Everything is drawn by code on the game's pixel grid; the
## look is in `style`.

## Visuals of the emitter, the beam and its hits.
@export var style: BeamStyle

var _effects: PixelEffects
## Stats of the shot in progress (null = nothing showing).
var _stats: WeaponLevel
var _direction: Vector2 = Vector2.RIGHT
var _locked: bool = false
## Emitter size of this shot (the level may change during it).
var _radius: int = 4
## Emitter's ground point in the world, fixed for the whole shot.
var _anchor: Vector2 = Vector2.ZERO
## Game seconds since the shot started (hits), and the same clock advanced
## every frame (drawing).
var _time: float = 0.0
var _visual: float = 0.0
var _pulse_index: int = 0
var _next_hit: float = 0.0
## When the beam comes out and goes out (from the start of the shot). The
## end comes earlier if the shot is cut.
var _fire_start: float = 0.0
var _fire_end: float = 0.0
var _off_announced: bool = false
## Random seed of this shot (zigzag shapes).
var _seed: int = 0
## Branches of the pulses: where they leave the beam (px from the mouth),
## where they point (from that point) and when they appeared.
var _branch_along: PackedFloat32Array = PackedFloat32Array()
var _branch_reach: PackedVector2Array = PackedVector2Array()
var _branch_times: PackedFloat32Array = PackedFloat32Array()
## Per line of the emitter: when it appears (and, scaled, when it goes), and
## its sideways shift while it flickers in or out.
var _line_times: PackedFloat32Array = PackedFloat32Array()
var _line_shifts: PackedInt32Array = PackedInt32Array()
var _drawn_last_frame: bool = false
## The emitter and the beam are drawn on these children, in world
## coordinates (`top_level`: they don't move with the player). The beam's is
## above the characters; the emitter's is sorted with the player.
var _emitter_canvas: Node2D
var _beam_canvas: Node2D


func _ready() -> void:
	super()
	if style == null:
		push_error("Laser has no style")
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	_emitter_canvas = Node2D.new()
	_emitter_canvas.top_level = true
	_emitter_canvas.draw.connect(_draw_emitter)
	add_child(_emitter_canvas)
	_beam_canvas = Node2D.new()
	_beam_canvas.top_level = true
	_beam_canvas.z_index = 1
	_beam_canvas.draw.connect(_draw_beam)
	add_child(_beam_canvas)


func _attack(current: WeaponLevel) -> void:
	if style == null:
		return
	_stats = current
	_radius = style.emitter_radius(level)
	# Only where the emitter appears; the aim itself is locked at the charge.
	var side: float = 1.0 if attack_direction().x >= 0.0 else -1.0
	_anchor = player.global_position + Vector2(style.emitter_side * side, 0.0)
	_locked = false
	_time = 0.0
	_visual = 0.0
	_pulse_index = 0
	_fire_start = style.appear_time + style.charge_time
	_fire_end = _fire_start + current.duration
	_next_hit = _fire_start
	_off_announced = false
	_seed = randi()
	_branch_along.clear()
	_branch_reach.clear()
	_branch_times.clear()
	_shuffle_lines()
	# The cooldown counts after the whole sequence.
	_cooldown_left += _fire_end + style.off_time


func _physics_process(delta: float) -> void:
	super(delta)
	if _stats == null:
		return
	_time += delta
	if _time - delta >= _fire_end:
		return
	if not player.can_attack():
		_cut()
		return
	if not _locked and _time >= style.appear_time:
		_locked = true
		_direction = attack_direction()
		Events.sound_requested.emit(&"laser_charge", _emitter_ground())
	while _time >= _next_hit and _next_hit < _fire_end:
		if _pulse_index == 0:
			_on_fire()
		_pulse(_pulse_index)
		_pulse_index += 1
		_next_hit += maxf(_stats.hit_interval, 0.02)
	if _time >= _fire_end and not _off_announced:
		_off_announced = true
		Events.sound_requested.emit(&"laser_off", _emitter_ground())


## The beam comes out.
func _on_fire() -> void:
	Events.sound_requested.emit(&"laser_fire", _emitter_ground())
	if style.shake_from_level > 0 and level >= style.shake_from_level and style.shake_amount > 0.0:
		Events.screen_shake.emit(style.shake_amount)


## One pulse of damage along the whole beam, and its branches.
func _pulse(_index: int) -> void:
	_add_branches()
	_hit_line(damage_of(_stats))


## Short branches toward enemies near the beam (the closest ones along it
## first); without enemies near, toward random sides. Only visual.
func _add_branches() -> void:
	var origin: Vector2 = _emitter_ground() + _direction * (_radius + 1.0)
	var tip: Vector2 = origin + _direction * _stats.reach
	var near: PackedInt32Array = enemies.query_line(origin, tip, _stats.width * 0.5 + style.branch_search)
	var count: int = style.branch_count(level)
	var side: Vector2 = _direction.orthogonal()
	for k: int in count:
		var along: float = randf() * _stats.reach
		var toward: Vector2 = side if randf() < 0.5 else -side
		if not near.is_empty():
			var target: Vector2 = enemies.position_of(near[randi() % near.size()])
			along = clampf((target - origin).dot(_direction), 0.0, _stats.reach)
			var away: Vector2 = target - (origin + _direction * along)
			if away.length() > 1.0:
				toward = away.normalized()
		var length: float = randf_range(style.branch_length.x, style.branch_length.y)
		_branch_along.append(along)
		_branch_reach.append(toward * length)
		_branch_times.append(_time)


## Damages every enemy on the beam's line, with sparks.
func _hit_line(damage: float) -> void:
	var origin: Vector2 = _emitter_ground()
	var tip: Vector2 = origin + _direction * _stats.reach
	var hits: PackedInt32Array = enemies.query_line(origin, tip, _stats.width * 0.5)
	if _effects != null:
		# Positions first: indices are invalid after apply_damage.
		for k: int in mini(hits.size(), style.max_sparks_per_hit):
			_effects.emit(style.hit_burst, enemies.position_of(hits[k]), style.emitter_height, level, _direction)
		_effects.emit(style.tip_burst, tip, style.emitter_height, level, _direction)
	if not hits.is_empty():
		Events.sound_requested.emit(&"laser_hit", enemies.position_of(hits[0]))
	enemies.apply_damage(hits, damage, _direction, data.knockback)


## Ends the shot now (the player can't attack: transition, death...): the
## beam and the emitter go through their "off" part.
func _cut() -> void:
	_fire_end = minf(_fire_end, _visual)
	_fire_start = minf(_fire_start, _fire_end)
	_off_announced = true


func _process(delta: float) -> void:
	if _stats == null:
		if _drawn_last_frame:
			_redraw()
		return
	_visual += delta
	if _visual >= _fire_end + style.off_time:
		_stats = null
	_redraw()


func _redraw() -> void:
	_emitter_canvas.queue_redraw()
	_beam_canvas.queue_redraw()


func _emitter_ground() -> Vector2:
	return _anchor


## Center of the emitter in the world (in the air).
func _emitter_center() -> Vector2:
	return (_anchor + Vector2(0.0, -style.emitter_height)).floor()


## Where the beam starts: the emitter's tip on the side of the shot.
func _mouth() -> Vector2:
	return _emitter_center() + Vector2(0.5, 0.5) + _direction * (_radius + 1.0)


func _shuffle_lines() -> void:
	var count: int = _radius * 2 + 1
	_line_times.resize(count)
	_line_shifts.resize(count)
	var order: Array[int] = []
	for i: int in count:
		order.append(i)
	order.shuffle()
	for k: int in count:
		_line_times[order[k]] = float(k) / count
		_line_shifts[k] = randi_range(-style.line_jitter, style.line_jitter)


## The conjured emitter: a diamond of pixels, cyan border and magenta core.
## It is assembled line by line while it appears and taken apart the same way
## while the beam goes out; each line flickers sideways as it comes and goes.
## During the charge the core lights up in steps and stays lit while firing.
## At max level a glow pulses around it.
func _draw_emitter() -> void:
	_drawn_last_frame = _stats != null
	if _stats == null:
		return
	var radius: int = _radius
	var center: Vector2 = _emitter_center()
	var core: Color = style.emitter_core_color
	if _visual >= style.appear_time and _visual < _fire_end:
		var charge: float = clampf((_visual - style.appear_time) / maxf(style.charge_time, 0.001), 0.0, 1.0)
		var steps: int = maxi(style.charge_steps, 1)
		core = style.emitter_core_color.lerp(style.emitter_charged_color, ceilf(charge * steps) / steps)
	var assembled: bool = _visual >= style.appear_time and _visual < _fire_end
	if assembled and level >= style.glow_from_level:
		var grow: int = 1 + (floori(_visual / maxf(style.glow_interval, 0.001)) % 2)
		_draw_diamond_outline(_emitter_canvas, center, radius + grow, style.glow_color)
	for line: int in radius * 2 + 1:
		var y: int = line - radius
		var shift: int = _line_shift(line)
		if shift == 999:
			continue
		var half: int = radius - absi(y)
		for x: int in range(-half, half + 1):
			var border: bool = absi(x) == half or absi(y) == radius
			_emitter_canvas.draw_rect(Rect2(center + Vector2(x + shift, y), Vector2.ONE), style.emitter_border_color if border else core)


## Sideways shift of a line of the emitter now, or 999 if it isn't showing.
func _line_shift(line: int) -> int:
	var flicker: float = style.line_jitter_time
	if _visual < style.appear_time:
		var shows_at: float = _line_times[line] * style.appear_time * 0.8
		if _visual < shows_at:
			return 999
		return _line_shifts[line] if _visual < shows_at + flicker else 0
	if _visual >= _fire_end:
		var goes_at: float = _fire_end + _line_times[line] * style.off_time * 0.8 + flicker
		if _visual >= goes_at:
			return 999
		return _line_shifts[line] if _visual >= goes_at - flicker else 0
	return 0


## The beam and, during the charge, the dashed aim line.
func _draw_beam() -> void:
	if _stats == null or not _locked:
		return
	if _visual < _fire_start:
		_draw_aim_line()
	elif _visual < _fire_end:
		_draw_firing(_visual - _fire_start)
	elif _fire_end > _fire_start:
		_draw_off(clampf((_visual - _fire_end) / maxf(style.off_time, 0.001), 0.0, 1.0))


## A 1 px dashed line from the mouth to the reach, its dashes moving toward
## the tip.
func _draw_aim_line() -> void:
	var start: Vector2 = _mouth()
	var period: int = maxi(style.aim_dash + style.aim_gap, 1)
	var offset: int = floori((_visual - style.appear_time) * style.aim_dash_speed)
	for d: int in ceili(_stats.reach):
		if posmod(d - offset, period) < style.aim_dash:
			_beam_canvas.draw_rect(Rect2((start + _direction * d).floor(), Vector2.ONE), style.aim_line_color)


## The joints of the zigzag (from the mouth to the tip) for one redraw step.
func _zigzag(step: int, reach: float) -> PackedVector2Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(_seed + step * 7919)
	var mouth: Vector2 = _mouth()
	var side: Vector2 = _direction.orthogonal()
	var deviation: float = float(style.deviation(level))
	var points: PackedVector2Array = PackedVector2Array([mouth])
	var along: float = style.joint_spacing
	while along < reach - style.joint_spacing * 0.5:
		points.append(mouth + _direction * along + side * rng.randf_range(-deviation, deviation))
		along += style.joint_spacing + rng.randf_range(-style.joint_spacing_jitter, style.joint_spacing_jitter)
	points.append(mouth + _direction * reach)
	return points


## The beam while it is on (`time` since it came out): a zigzag with the
## beam's layers, drawn anew every `redraw_interval`, the branches of the
## recent pulses and a flash at the mouth.
func _draw_firing(time: float) -> void:
	var extension: float = clampf(time / maxf(style.extend_time, 0.001), 0.0, 1.0)
	var points: PackedVector2Array = _zigzag(floori(time / maxf(style.redraw_interval, 0.001)), _stats.reach * extension)
	for layers: int in [3, 2, 1]:
		for k: int in points.size() - 1:
			_draw_layer(points[k], points[k + 1], layers)
	_draw_branches()
	if time < style.muzzle_flash_time:
		var size: int = style.max_level_flash_size if level >= style.shake_from_level else style.muzzle_flash_size
		_draw_diamond(_beam_canvas, _mouth(), size, style.core_color)


## One layer of the beam (3 = magenta outline, 2 = cyan, 1 = white core)
## along one piece. Drawn layer by layer over the whole zigzag, so the outline
## of a piece never covers the core of the next.
func _draw_layer(from: Vector2, to: Vector2, layer: int) -> void:
	var inner: float = maxf(_stats.width - style.outline_pixels * 2.0, 1.0)
	match layer:
		3:
			_draw_thick_line(_beam_canvas, from, to, _stats.width, style.outline_color)
		2:
			_draw_thick_line(_beam_canvas, from, to, inner, style.inner_color)
		_:
			_draw_thick_line(_beam_canvas, from, to, maxf(roundf(inner * style.core_fraction), 1.0), style.core_color)


## Each branch: a thin zigzag of `branch_joints` joints from the beam toward
## its end, cyan with a white core, while it lasts.
func _draw_branches() -> void:
	var mouth: Vector2 = _mouth()
	for k: int in _branch_times.size():
		var age: float = _visual - _branch_times[k]
		if age < 0.0 or age > style.branch_time:
			continue
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = hash(_seed + k * 31 + floori(age / maxf(style.redraw_interval, 0.001)))
		var start: Vector2 = mouth + _direction * _branch_along[k]
		var reach: Vector2 = _branch_reach[k]
		var side: Vector2 = reach.normalized().orthogonal()
		var previous: Vector2 = start
		var joints: int = maxi(style.branch_joints, 0)
		for j: int in joints + 1:
			var point: Vector2 = start + reach * float(j + 1) / (joints + 1)
			if j < joints:
				point += side * rng.randf_range(-style.branch_jitter, style.branch_jitter)
			_draw_thick_line(_beam_canvas, previous, point, 2.0, style.branch_color)
			_draw_thick_line(_beam_canvas, previous, point, 1.0, style.branch_core_color)
			previous = point


## The beam going out (`progress` 0..1): the last zigzag breaks into its
## pieces, which vanish in random order and thin in steps.
func _draw_off(progress: float) -> void:
	var step: int = floori((_fire_end - _fire_start) / maxf(style.redraw_interval, 0.001))
	var points: PackedVector2Array = _zigzag(step, _stats.reach)
	var layers: int = 3 - floori(progress * 3.0)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(_seed + 104729)
	var keep: PackedByteArray = PackedByteArray()
	for k: int in points.size() - 1:
		keep.append(1 if rng.randf() >= progress else 0)
	for layer: int in [3, 2, 1]:
		if layer > layers:
			continue
		for k: int in points.size() - 1:
			if keep[k] == 1:
				# A gap at each end: the pieces come apart.
				var piece: Vector2 = points[k + 1] - points[k]
				var gap: Vector2 = piece.normalized() * minf(progress * 4.0, piece.length() * 0.3)
				_draw_layer(points[k] + gap, points[k + 1] - gap, layer)


## The beam's layers for a width: a magenta outline on both sides, cyan
## inside and a white core. `layers` 3 = all, 2 = without the outline,
## 1 = only the core.
func _draw_layers(from: Vector2, to: Vector2, width: float, layers: int) -> void:
	var inner: float = maxf(width - style.outline_pixels * 2.0, 1.0)
	var core: float = maxf(roundf(inner * style.core_fraction), 1.0)
	if layers >= 3:
		_draw_thick_line(_beam_canvas, from, to, width, style.outline_color)
	if layers >= 2:
		_draw_thick_line(_beam_canvas, from, to, inner, style.inner_color)
	_draw_thick_line(_beam_canvas, from, to, core, style.core_color)


## A straight line `thickness` pixels thick, on the pixel grid: one run of
## pixels across the line for each pixel along its longer axis.
static func _draw_thick_line(canvas: CanvasItem, from: Vector2, to: Vector2, thickness: float, color: Color) -> void:
	var delta: Vector2 = to - from
	var length: float = delta.length()
	if length < 0.5:
		return
	if absf(delta.x) >= absf(delta.y):
		var steps: int = ceili(absf(delta.x))
		var run: float = maxf(roundf(thickness * length / absf(delta.x)), 1.0)
		for s: int in steps + 1:
			var point: Vector2 = from.lerp(to, float(s) / steps)
			canvas.draw_rect(Rect2(floorf(point.x), floorf(point.y - run / 2.0), 1.0, run), color)
	else:
		var steps: int = ceili(absf(delta.y))
		var run: float = maxf(roundf(thickness * length / absf(delta.y)), 1.0)
		for s: int in steps + 1:
			var point: Vector2 = from.lerp(to, float(s) / steps)
			canvas.draw_rect(Rect2(floorf(point.x - run / 2.0), floorf(point.y), run, 1.0), color)


## A filled diamond of pixels (|x| + |y| <= size) centered on a point.
static func _draw_diamond(canvas: CanvasItem, at: Vector2, size: int, color: Color) -> void:
	var center: Vector2 = at.floor()
	for y: int in range(-size, size + 1):
		var half: int = size - absi(y)
		canvas.draw_rect(Rect2(center + Vector2(-half, y), Vector2(half * 2 + 1, 1.0)), color)


## The outline of a diamond of pixels (|x| + |y| == size).
static func _draw_diamond_outline(canvas: CanvasItem, at: Vector2, size: int, color: Color) -> void:
	var center: Vector2 = at.floor()
	for y: int in range(-size, size + 1):
		var half: int = size - absi(y)
		canvas.draw_rect(Rect2(center + Vector2(-half, y), Vector2.ONE), color)
		if half > 0:
			canvas.draw_rect(Rect2(center + Vector2(half, y), Vector2.ONE), color)
