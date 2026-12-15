class_name FlickerEffect
extends Node2D
## The player jumping between eras like a TV channel being changed (numbers in
## PortalRules "Flicker"). The player stands still; their current frame is
## taken apart into its pixels (blocks of the game's pixel grid) and each
## pixel is recolored by its brightness with one era's palette. The palette
## changes slowly at first and faster and faster; on every change the body
## shifts 1 or 2 pixels sideways, like interference. Only the colors and the
## shift change: the shape is never stretched or turned.
## The EraDirector drives it with real time (advance()).

const MIN_ALPHA: float = 0.5

static var _cache_positions: Dictionary[Texture2D, PackedVector2Array] = {}
static var _cache_colors: Dictionary[Texture2D, PackedColorArray] = {}

var _rules: PortalRules
var _time: float = 0.0
var _active: bool = false
var _origin: Vector2 = Vector2.ZERO
var _positions: PackedVector2Array = PackedVector2Array()
## Brightness of each pixel (0..1), picks the shade in the palette.
var _brightness: PackedFloat32Array = PackedFloat32Array()
## Times (from the start) when the palette changes, and the shift after each.
var _changes: PackedFloat32Array = PackedFloat32Array()
var _shifts: PackedInt32Array = PackedInt32Array()
var _change_index: int = 0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Takes `texture` (drawn with its top-left corner at `top_left`) apart and
## starts flickering it.
func start(texture: Texture2D, top_left: Vector2, rules: PortalRules) -> void:
	_rules = rules
	_time = 0.0
	_change_index = 0
	_origin = top_left.round()
	_read_pixels(texture)
	_positions = _cache_positions[texture]
	var colors: PackedColorArray = _cache_colors[texture]
	_brightness.resize(colors.size())
	var darkest: float = INF
	var brightest: float = -INF
	for i: int in colors.size():
		_brightness[i] = colors[i].get_luminance()
		darkest = minf(darkest, _brightness[i])
		brightest = maxf(brightest, _brightness[i])
	# Spread the brightness over the whole range, so every shade is used.
	for i: int in colors.size():
		_brightness[i] = (_brightness[i] - darkest) / maxf(brightest - darkest, 0.001)
	_plan_changes()
	_active = not _positions.is_empty()
	queue_redraw()


func advance(real_delta: float) -> void:
	if not _active:
		return
	_time += real_delta
	while _change_index < _changes.size() and _time >= _changes[_change_index]:
		_change_index += 1
	if _time >= _rules.flicker_time:
		_active = false
	queue_redraw()


func _draw() -> void:
	if not _active or _rules.flicker_palettes.is_empty():
		return
	draw_set_transform(-global_position)
	var palette: PackedColorArray = _rules.flicker_palettes[_change_index % _rules.flicker_palettes.size()]
	if palette.is_empty():
		return
	var shift: Vector2 = Vector2(_shifts[_change_index - 1] if _change_index > 0 else 0, 0.0)
	var last: int = palette.size() - 1
	for i: int in _positions.size():
		var shade: int = clampi(floori(_brightness[i] * palette.size()), 0, last)
		draw_rect(Rect2(_origin + _positions[i] + shift, Vector2.ONE), palette[shade])


## When the palette changes: the interval shrinks from flicker_interval.x to
## flicker_interval.y over the effect; each change shifts the body sideways.
func _plan_changes() -> void:
	_changes.clear()
	_shifts.clear()
	var total: float = _rules.flicker_time
	var t: float = 0.0
	var side: int = 1 if randf() < 0.5 else -1
	while true:
		var progress: float = clampf(t / maxf(total, 0.001), 0.0, 1.0)
		t += maxf(lerpf(_rules.flicker_interval.x, _rules.flicker_interval.y, pow(progress, _rules.flicker_ease)), 0.01)
		if t >= total:
			break
		_changes.append(t)
		# 1 or 2 pixels, to alternating sides, so it jitters around its spot.
		side = -side
		_shifts.append(side * randi_range(1, maxi(_rules.flicker_shift, 1)))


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
