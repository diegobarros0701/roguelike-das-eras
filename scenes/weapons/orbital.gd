class_name Orbital
extends AreaWeapon
## Ataque orbital (provisional name): a strike from the sky on a random enemy
## visible on screen (it doesn't use the aim). Sequence of AreaWeapon:
## 1. warning: the area appears on the ground as a 2:1 ellipse, a dashed
##    magenta ring closes in to its size and a thin line of light lights up
##    from the top of the screen down to its center;
## 2. on (variation "torch", a blowtorch): a thin, concentrated beam comes
##    down and stays 2 s on the point. Where it touches, a short flame sprays
##    sideways and sparks fly out in a fan; the ground under it glows white,
##    cyan and magenta and grows a little. The area is a damage zone: whoever
##    stands in it is hit every 0.4 s (5 pulses), whoever leaves stops;
## 3. off: the beam is cut from the top down and the molten mark cools down
##    and vanishes in steps.
## The point is where the chosen enemy will be at the end of the warning
## (aimed ahead), and stays fixed once chosen (it doesn't follow the enemy).
## Everything is drawn by code on the game's pixel grid; the look is in
## `style`.


## Molten marks left on the ground: centers, radii and when they appeared
## (on `_mark_clock`, which runs even between attacks).
var _mark_centers: PackedVector2Array = PackedVector2Array()
var _mark_radii: PackedFloat32Array = PackedFloat32Array()
var _mark_times: PackedFloat32Array = PackedFloat32Array()
var _mark_clock: float = 0.0
var _next_spark: float = 0.0


func _process(delta: float) -> void:
	_mark_clock += delta
	while not _mark_times.is_empty() and _mark_clock - _mark_times[0] > style.melt_time:
		_mark_centers.remove_at(0)
		_mark_radii.remove_at(0)
		_mark_times.remove_at(0)
	if is_on() and _effects != null:
		var factor: int = style.more_sparks_factor if level >= style.more_sparks_from_level else 1
		while _visual >= _next_spark:
			for k: int in factor:
				_effects.emit(style.spark_burst, _center, 2.0, level, Vector2.from_angle(randf() * TAU))
			_next_spark += maxf(style.spark_interval, 0.01)
	super(delta)


func _lingering() -> bool:
	return not _mark_times.is_empty()


## Radius of the glowing pool now: it grows from its start size (wider at
## max level) to the whole damage zone when the beam goes out.
func _pool_radius(progress: float) -> float:
	var start: float = style.pool_start_scale
	if level >= style.more_sparks_from_level:
		start *= style.max_level_pool_scale
	return _radius * lerpf(minf(start, 1.0), 1.0, progress)


func _on_warning() -> void:
	Events.sound_requested.emit(&"orbital_warning", _center)


func _on_land() -> void:
	super()
	Events.sound_requested.emit(&"orbital_impact", _center)
	Events.sound_requested.emit(&"orbital_hum", _center)
	_next_spark = _on_start


func _on_off() -> void:
	Events.sound_requested.emit(&"orbital_off", _center)
	_mark_centers.append(_center)
	_mark_radii.append(_radius)
	_mark_times.append(_mark_clock)


func _draw_ground(canvas: Node2D) -> void:
	_draw_marks(canvas)
	if _stats == null:
		return
	if _visual < _on_start:
		_draw_warning_ground(canvas)
	elif _visual < _on_end:
		# The damage zone stays outlined; the pool glows in the middle.
		draw_ground_ellipse(canvas, _center, _radius, style.area_fill_color, true)
		draw_ground_ellipse(canvas, _center, _radius, style.area_edge_color, false)
		var progress: float = clampf((_visual - _on_start) / maxf(_on_end - _on_start, 0.001), 0.0, 1.0)
		# The pool (white center, cyan, magenta edge) grows until its edge
		# reaches the edge of the damage zone when the beam goes out.
		var pool: float = _pool_radius(progress)
		var rings: int = style.pool_colors.size()
		for k: int in rings:
			draw_ground_ellipse(canvas, _center, roundf(pool * float(rings - k) / rings), style.pool_colors[rings - 1 - k], true)
	else:
		var alpha: float = stepped(1.0 - off_progress(), style.fade_steps)
		draw_ground_ellipse(canvas, _center, _radius, Color(style.area_edge_color, style.area_edge_color.a * alpha), false)


## The molten marks, each cooling through `melt_colors`, one step at a time.
func _draw_marks(canvas: Node2D) -> void:
	if style.melt_colors.is_empty():
		return
	for k: int in _mark_times.size():
		var age: float = (_mark_clock - _mark_times[k]) / maxf(style.melt_time, 0.001)
		var step: int = clampi(floori(age * style.melt_colors.size()), 0, style.melt_colors.size() - 1)
		draw_ground_ellipse(canvas, _mark_centers[k], _mark_radii[k], style.melt_colors[step], true)


## The area and the dashed ring closing in to it.
func _draw_warning_ground(canvas: Node2D) -> void:
	var progress: float = warning_progress()
	draw_ground_ellipse(canvas, _center, _radius, style.area_fill_color, true)
	draw_ground_ellipse(canvas, _center, _radius, style.area_edge_color, false)
	var ring: float = _radius * (1.0 + style.ring_start_scale * (1.0 - progress))
	var crawl: int = floori(_visual * 30.0)
	draw_dashed_ellipse(canvas, _center, roundf(ring), style.ring_dash, style.ring_gap, crawl, style.ring_color)


func _draw_sky(canvas: Node2D) -> void:
	if _stats == null:
		return
	var top: float = floorf(visible_rect().position.y) - 8.0
	if _visual < _on_start:
		# The line of light grows down from the top and flickers.
		var progress: float = warning_progress()
		if floori(_visual / maxf(style.sky_line_flicker, 0.001)) % 3 == 2:
			return
		var bottom: float = lerpf(top, _center.y, progress)
		canvas.draw_rect(Rect2(_center.x, top, 1.0, maxf(bottom - top, 1.0)), style.sky_line_color)
	elif _visual < _on_end:
		var step: int = floori(_visual / maxf(style.flicker_interval, 0.001))
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = hash(step * 7919 + int(_center.x))
		var width: int = maxi(style.torch_width(level) + rng.randi_range(-1, 0), 1)
		_draw_column(canvas, top, width, _center.y)
		_draw_flame(canvas, rng)
	else:
		# Off: the beam is cut from the top down.
		var cut: float = lerpf(top, _center.y, off_progress())
		_draw_column(canvas, cut, style.torch_width(level), _center.y)


## A beam of light from `top` down to `bottom` over the center: cyan edges
## and a white core.
func _draw_column(canvas: Node2D, top: float, width: int, bottom: float) -> void:
	var height: float = floorf(bottom) - floorf(top) + 1.0
	if height <= 0.0:
		return
	var left: float = _center.x - floorf(width / 2.0)
	canvas.draw_rect(Rect2(left, floorf(top), width, height), style.column_edge_color)
	var core: int = maxi(roundi(width * style.column_core_fraction), 1)
	canvas.draw_rect(Rect2(_center.x - floorf(core / 2.0), floorf(top), core, height), style.column_core_color)


## The flame spraying sideways where the beam touches the ground: a few rows
## of pixels, longest at the ground, white in the middle, cyan then magenta
## outward, a new shape every `flicker_interval`.
func _draw_flame(canvas: Node2D, rng: RandomNumberGenerator) -> void:
	var colors: int = style.flame_colors.size()
	if colors == 0:
		return
	for row: int in maxi(style.flame_height, 1):
		var y: float = _center.y - row
		for side: float in [-1.0, 1.0]:
			var length: int = rng.randi_range(style.flame_length.x, style.flame_length.y) - row * 2
			for x: int in maxi(length, 0):
				var color: Color = style.flame_colors[mini(x * colors / maxi(length, 1), colors - 1)]
				canvas.draw_rect(Rect2(_center.x + side * (x + 1) - (1.0 if side < 0.0 else 0.0), y, 1.0, 1.0), color)
