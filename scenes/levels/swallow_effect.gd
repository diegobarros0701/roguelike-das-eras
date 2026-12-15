class_name SwallowEffect
extends Node2D
## The portal swallowing the player like a cartoon vacuum ("spaghettification"),
## in one continuous motion (numbers in PortalRules "Swallow").
##
## The body is a segment along the line body -> portal mouth (the ring's
## center), between a back tip and a front tip. Both tips start at the speed
## the player already had and speed up: the front one reaches the mouth at
## `front_arrival` of the time and keeps being pulled in (out of sight, so the
## visible front stays at the mouth), the back one gets there at the end. Each slice of the body (pixels at the same distance along the line)
## goes to its share of the segment, so the body stretches as it moves. The
## longer it gets the thinner it is (its area is kept), thinner near the
## portal (taper). Whatever passes the mouth is not drawn: it flows in.
##
## It works like a textured strip, but on the game's pixels: the player's
## frame is taken apart into its pixels, each drawn as one block of the game's
## pixel grid, so nothing is resampled or turned. A stretched pixel repeats
## along the line so the body has no holes.
## The EraDirector drives it with real time (advance()).

## Pixels more transparent than this are not part of the body.
const MIN_ALPHA: float = 0.5
## Longest run of blocks drawn behind a stretched pixel.
const MAX_RUN: int = 12

## Pixels of each frame texture already taken apart: positions inside the
## texture and colors. Shared, so the same frame is only read once.
static var _cache_positions: Dictionary[Texture2D, PackedVector2Array] = {}
static var _cache_colors: Dictionary[Texture2D, PackedColorArray] = {}

var _rules: PortalRules
var _time: float = 0.0
var _active: bool = false
## Center of the body, the line toward the mouth (axis) and across it.
var _center: Vector2 = Vector2.ZERO
var _axis: Vector2 = Vector2.UP
var _across: Vector2 = Vector2.RIGHT
## Distance from the center to the mouth along the axis (px).
var _mouth: float = 0.0
## Along the axis, from the center: where the back and front tips start.
var _back_start: float = 0.0
var _front_start: float = 0.0
## Speed the tips start with (px per second, along the axis).
var _start_speed: float = 0.0

var _colors: PackedColorArray = PackedColorArray()
## 0 = back tip, 1 = front tip.
var _u: PackedFloat32Array = PackedFloat32Array()
## Signed distance from the axis (px).
var _side: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	# Drawn in world coordinates, recomputed every frame.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Takes `texture` (drawn with its top-left corner at `top_left`) apart and
## starts swallowing it into `mouth`. `speed` is how fast the player was
## already moving toward the mouth (px/s), so the motion goes on without a jolt.
func start(texture: Texture2D, top_left: Vector2, mouth: Vector2, speed: float, rules: PortalRules) -> void:
	_rules = rules
	_time = 0.0
	_read_pixels(texture)
	var origin: Vector2 = top_left.round()
	var positions: PackedVector2Array = _cache_positions[texture]
	var count: int = positions.size()
	_colors = _cache_colors[texture]
	var sum: Vector2 = Vector2.ZERO
	for point: Vector2 in positions:
		sum += point
	_center = origin + sum / maxf(count, 1)
	var to_mouth: Vector2 = mouth - _center
	_axis = to_mouth.normalized() if not to_mouth.is_zero_approx() else Vector2.UP
	_across = Vector2(-_axis.y, _axis.x)
	_mouth = to_mouth.length()

	var along: PackedFloat32Array = PackedFloat32Array()
	along.resize(count)
	_side.resize(count)
	_u.resize(count)
	_back_start = INF
	_front_start = -INF
	for i: int in count:
		var offset: Vector2 = origin + positions[i] - _center
		along[i] = offset.dot(_axis)
		_side[i] = offset.dot(_across)
		_back_start = minf(_back_start, along[i])
		_front_start = maxf(_front_start, along[i])
	var length: float = maxf(_front_start - _back_start, 1.0)
	for i: int in count:
		_u[i] = (along[i] - _back_start) / length
	# Already past the mouth (it starts very close): the front tip waits there.
	_front_start = minf(_front_start, _mouth)
	_start_speed = maxf(speed, 0.0)
	_active = count > 0
	queue_redraw()


## Advances the effect by `real_delta` seconds.
func advance(real_delta: float) -> void:
	if not _active:
		return
	_time += real_delta
	if _time >= _rules.swallow_time:
		_active = false
	queue_redraw()


func is_finished() -> bool:
	return not _active


func _draw() -> void:
	if not _active:
		return
	# Everything below is in world coordinates.
	draw_set_transform(-global_position)
	var rules: PortalRules = _rules
	var total: float = maxf(rules.swallow_time, 0.001)
	# The front tip goes on past the mouth (hidden), so the body keeps
	# stretching while it flows in; the back tip stops at the mouth.
	var front: float = _tip(_front_start, total * clampf(rules.front_arrival, 0.01, 1.0), rules.front_ease, false)
	var back: float = _tip(_back_start, total, rules.back_ease, true)
	var start_length: float = maxf(_front_start - _back_start, 1.0)
	var length: float = maxf(front - back, 1.0)
	var stretch: float = maxf(length / start_length, 1.0)
	# Area kept: twice as long, half as wide; the taper grows with the stretch.
	var width: float = 1.0 / stretch
	var taper: float = rules.taper * (1.0 - width)
	# A stretched pixel repeats along the line, so the body has no holes. The
	# body only gets narrower, so one-pixel blocks never leave gaps sideways.
	var run: int = mini(ceili(stretch), MAX_RUN)
	for i: int in _u.size():
		var u: float = _u[i]
		var along: float = back + u * length
		if along > _mouth:
			continue
		var slice_width: float = maxf(width * (1.0 + taper * (0.5 - u)), rules.min_width)
		var point: Vector2 = _center + _axis * along + _across * _side[i] * slice_width
		_draw_run(point, run, _colors[i])


## Position of a tip along the axis now. It leaves `start` at the speed the
## player had, reaches the mouth at `arrival` seconds going `ease` times its
## average speed (so it speeds up into the portal), and then stops there
## (`stop`) or goes on at that speed. A smooth curve (cubic Hermite) joins the
## two speeds; with a fast start it slows down first, holding back.
func _tip(start: float, arrival: float, ease: float, stop: bool) -> float:
	var distance: float = maxf(_mouth - start, 0.0)
	var end_slope: float = distance * maxf(ease, 0.0)
	if _time >= arrival:
		if stop:
			return _mouth
		return _mouth + end_slope / arrival * (_time - arrival)
	var t: float = _time / arrival
	# Slopes are per the whole curve; at most 3x the distance keeps it from
	# going backward.
	var start_slope: float = minf(_start_speed * arrival, distance * 3.0)
	end_slope = minf(end_slope, distance * 3.0)
	var t2: float = t * t
	var t3: float = t2 * t
	return start + (t3 - 2.0 * t2 + t) * start_slope + (-2.0 * t3 + 3.0 * t2) * distance + (t3 - t2) * end_slope


## A block at `head` and `length - 1` more behind it (away from the portal).
func _draw_run(head: Vector2, length: int, color: Color) -> void:
	for step: int in length:
		draw_rect(Rect2((head - _axis * step).round(), Vector2.ONE), color)


static func _read_pixels(texture: Texture2D) -> void:
	if _cache_positions.has(texture):
		return
	var positions: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	var image: Image = texture.get_image()
	if image != null:
		if image.is_compressed():
			image.decompress()
		for y: int in image.get_height():
			for x: int in image.get_width():
				var color: Color = image.get_pixel(x, y)
				if color.a >= MIN_ALPHA:
					positions.append(Vector2(x, y))
					colors.append(Color(color, 1.0))
	_cache_positions[texture] = positions
	_cache_colors[texture] = colors
