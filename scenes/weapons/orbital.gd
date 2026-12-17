class_name Orbital
extends AreaWeapon
## Zenith (formerly "Ataque orbital"; id `orbital`): a strike from the sky on a random enemy
## visible on screen (it doesn't use the aim). Sequence of AreaWeapon:
## 1. warning: the area appears on the ground as a 2:1 ellipse, a dashed
##    magenta ring closes in to its size and a thin line of light lights up
##    from the top of the screen down to its center;
## 2. on (variation "torch", a blowtorch of energy): a thin beam comes down
##    and stays 2 s on the point; near the ground it thickens and opens into
##    a cone of flame whose width and brightness flicker. Where it touches, a
##    short flame sprays sideways and many sparks fly out in a fan, bounce and
##    go out in steps; the ground glows in rings of pixels (white, cyan,
##    magenta) growing to the edge of the zone. The area is a damage zone:
##    whoever stands in it is hit every 0.4 s (5 pulses), whoever leaves stops;
## 3. off: the beam is cut from the top down and the mark cools in steps: the
##    white goes, the cyan shrinks, the magenta darkens, then it is gone.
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
var _spark_count: int = 0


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
				# A fan to one side, then the other, slightly up or down the ground.
				var side: float = -1.0 if (_spark_count + k) % 2 == 0 else 1.0
				_effects.emit(style.spark_burst, _center, 2.0, level, Vector2(side, randf_range(-0.6, 0.6)))
			_spark_count += factor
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
		# The damage zone stays outlined (no smooth fill: the ground shows);
		# the pool glows in the middle.
		draw_ground_ellipse(canvas, _center, _radius, style.area_edge_color, false)
		var progress: float = clampf((_visual - _on_start) / maxf(_on_end - _on_start, 0.001), 0.0, 1.0)
		# The pool grows until its edge reaches the edge of the damage zone
		# when the beam goes out.
		var colors: PackedColorArray = style.pool_colors
		if colors.size() >= 3:
			_draw_glow(canvas, _center, _pool_radius(progress), colors[0], colors[1], 0.5, colors[2], style.pool_dither_density)
	else:
		var alpha: float = stepped(1.0 - off_progress(), style.fade_steps)
		draw_ground_ellipse(canvas, _center, _radius, Color(style.area_edge_color, style.area_edge_color.a * alpha), false)


## A glowing ellipse on the ground that lets the ground show: a dither of
## single pixels inside (`inner` color up to `inner_share` of the radius,
## `outer` color beyond it), a solid line of `outer` at the edge and, when
## `center` is visible (alpha > 0), a solid spot where the beam touches:
## `center` ringed by `inner`.
func _draw_glow(canvas: Node2D, at: Vector2, radius: float, center: Color, inner: Color,
		inner_share: float, outer: Color, density: float) -> void:
	var split: float = roundf(radius * inner_share)
	if inner_share > 0.0:
		draw_ground_ellipse_dithered(canvas, at, split, inner, density)
	draw_ground_ellipse_dithered(canvas, at, radius, outer, density, split if inner_share > 0.0 else 0.0)
	draw_ground_ellipse(canvas, at, radius, outer, false)
	if center.a > 0.0:
		var spot: float = float(style.pool_center_radius(level))
		draw_ground_ellipse(canvas, at, spot + 1.0, inner, true)
		draw_ground_ellipse(canvas, at, spot, center, true)


## The marks cooling in five steps (see AreaStyle.melt_time), drawn like the
## pool: the white center goes, the cyan shrinks, the magenta darkens twice.
func _draw_marks(canvas: Node2D) -> void:
	if style.pool_colors.size() < 3:
		return
	var white: Color = style.pool_colors[0]
	var cyan: Color = style.pool_colors[1]
	var magenta: Color = style.pool_colors[2]
	var none: Color = Color(0.0, 0.0, 0.0, 0.0)
	var density: float = style.melt_dither_density
	for k: int in _mark_times.size():
		var age: float = (_mark_clock - _mark_times[k]) / maxf(style.melt_time, 0.001)
		var at: Vector2 = _mark_centers[k]
		var radius: float = _mark_radii[k]
		match clampi(floori(age * 5.0), 0, 4):
			0:
				_draw_glow(canvas, at, radius, white, cyan, 0.5, magenta, density)
			1:
				_draw_glow(canvas, at, radius, none, cyan, 0.5, magenta, density)
			2:
				_draw_glow(canvas, at, radius, none, cyan, 0.25, magenta, density)
			3:
				_draw_glow(canvas, at, radius, none, cyan, 0.0, _dark(0, magenta), density)
			_:
				_draw_glow(canvas, at, radius, none, cyan, 0.0, _dark(1, magenta), density)


func _dark(index: int, fallback: Color) -> Color:
	return style.melt_dark_colors[index] if index < style.melt_dark_colors.size() else fallback.darkened(0.5 * (index + 1))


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
		_draw_torch(canvas, top, rng)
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


## The blowtorch: a thin beam from `top` that, in its last `cone_height`
## pixels, thickens and opens into a cone of flame. Each row has a magenta
## edge, cyan middle and white core; the cone's width and the core's share
## (its brightness) flicker with `rng`, and on bright flickers the edge turns
## light cyan.
func _draw_torch(canvas: Node2D, top: float, rng: RandomNumberGenerator) -> void:
	var beam: int = maxi(style.torch_width(level), 1)
	var cone_top: float = _center.y - style.cone_height
	_draw_column(canvas, top, beam, cone_top)
	var bottom_width: int = maxi(style.cone_width(level) + rng.randi_range(-style.cone_flicker, style.cone_flicker), beam)
	var core_share: float = rng.randf_range(style.cone_core_fraction.x, style.cone_core_fraction.y)
	var bright: bool = core_share > lerpf(style.cone_core_fraction.x, style.cone_core_fraction.y, 0.6)
	var edge: Color = style.bright_edge_color if bright else style.torch_edge_color
	var rows: int = maxi(style.cone_height, 1)
	for row: int in rows + 1:
		var t: float = float(row) / rows
		# Opens faster near the ground, like a flame hitting a surface.
		var width: int = roundi(lerpf(beam, bottom_width, t * t))
		var middle: int = maxi(width - 2, 1)
		var core: int = maxi(roundi(middle * core_share), 1)
		var y: float = cone_top + row
		_draw_centered_row(canvas, y, width, edge)
		_draw_centered_row(canvas, y, middle, style.torch_middle_color)
		_draw_centered_row(canvas, y, core, style.torch_core_color)


func _draw_centered_row(canvas: Node2D, y: float, width: int, color: Color) -> void:
	canvas.draw_rect(Rect2(_center.x - floorf(width / 2.0), y, width, 1.0), color)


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
				@warning_ignore("integer_division")
				var color: Color = style.flame_colors[mini(x * colors / maxi(length, 1), colors - 1)]
				canvas.draw_rect(Rect2(_center.x + side * (x + 1) - (1.0 if side < 0.0 else 0.0), y, 1.0, 1.0), color)
