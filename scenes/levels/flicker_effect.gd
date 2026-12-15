class_name FlickerEffect
extends Node2D
## The player jumping between eras like a TV channel being changed (numbers in
## PortalRules "Flicker"). The player stands still; their current frame is
## taken apart into its pixels (blocks of the game's pixel grid) and each
## pixel is recolored by its brightness with one era's palette. The palette
## changes slowly at first and faster and faster; on every change the body
## shifts 1 or 2 pixels sideways, like interference. Only the colors and the
## shift change: the shape is never stretched or turned.
## Tether: first a thread of energy shoots from the portal and catches the
## player; it pulses in the same colors on every change, thicker and brighter
## as it charges. Then (pull()) the thread reels the player into the ring in a
## quick zip, leaving a streak of light in their colors; the body keeps its
## shape and the thread shortens with it.
## Reaction (anim), only when the portal takes the player by force (the
## deadline ran out; walking in on their own skips it): when the thread
## catches the player they turn to the portal and play their pull-resist
## animation in a loop (recolored like the rest) while the thread drags them
## over the ground, slowly at first and faster and faster, into the ring.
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
## Where the thread starts (the portal's ring) and the body's center.
var _anchor: Vector2 = Vector2.ZERO
var _body_center: Vector2 = Vector2.ZERO
## Where the feet go when pulled (the portal), and how far along (-1: not yet).
var _destination: Vector2 = Vector2.ZERO
var _feet: Vector2 = Vector2.ZERO
var _pull: float = -1.0
## Taken by force (the thread and the longer entry); false: walked in (the
## short flicker, no thread).
var _forced: bool = false
## Seconds of flickering before the pull (forced) or the cut (walked in).
var _flicker_time: float = 0.0
## The pull-resist animation (null: keep the first frame) and its frame now.
var _reaction: Player.Reaction
var _reaction_frame: int = -1
## Where the thread holds the body: (0..1 of its height, from the top).
var _chest_height: float = 0.4


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Takes `texture` (drawn with its top-left corner at `top_left`, feet at
## `feet`) apart and starts flickering it, tied by a thread to `anchor` (the
## ring); pull() reels the feet to `destination`.
## `reaction` is played from the moment the thread catches the player.
func start(texture: Texture2D, top_left: Vector2, reaction: Player.Reaction,
		feet: Vector2, anchor: Vector2, destination: Vector2, forced: bool, rules: PortalRules) -> void:
	_rules = rules
	_forced = forced
	_flicker_time = rules.tether_entry_time - rules.tether_zip_time if forced else rules.flicker_time
	_time = 0.0
	_change_index = 0
	_pull = -1.0
	_reaction = reaction
	_reaction_frame = -1
	_chest_height = rules.tether_chest_height
	_feet = feet.round()
	_anchor = anchor.round()
	_destination = destination.round()
	_load_frame(texture, top_left, false)
	_plan_changes()
	_active = not _positions.is_empty()
	queue_redraw()


## Takes a frame apart (mirrored left-right if asked): its pixels, their
## brightness and where the thread holds it (the chest).
func _load_frame(texture: Texture2D, top_left: Vector2, mirrored: bool) -> void:
	_origin = top_left.round()
	_read_pixels(texture)
	_positions = _cache_positions[texture]
	if mirrored:
		var width: float = texture.get_width() - 1.0
		var flipped: PackedVector2Array = _positions.duplicate()
		for i: int in flipped.size():
			flipped[i].x = width - flipped[i].x
		_positions = flipped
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
	# The chest: a band of rows a little below the top of the body, at the
	# middle of the pixels there.
	var top: float = INF
	var bottom: float = -INF
	for point: Vector2 in _positions:
		top = minf(top, point.y)
		bottom = maxf(bottom, point.y)
	var chest_row: float = roundf(lerpf(top, bottom, _chest_height))
	var sum: float = 0.0
	var count: int = 0
	for point: Vector2 in _positions:
		if absf(point.y - chest_row) <= 2.0:
			sum += point.x
			count += 1
	_body_center = (_origin + Vector2(sum / maxi(count, 1), chest_row)).round()


## Reels the body into the portal: `progress` 0 (where it stood) to 1 (inside).
func pull(progress: float) -> void:
	_pull = clampf(progress, 0.0, 1.0)
	# Y-sorted where the feet are now.
	position = _feet + _pull_offset()
	queue_redraw()


func _pull_offset() -> Vector2:
	var rules: PortalRules = _rules
	var way: Vector2 = _destination - _feet
	if _reaction != null:
		# Dragged over the ground from the catch until inside the ring, at the
		# end of the pull.
		var drag_time: float = rules.tether_entry_time - rules.tether_attach_time
		var drag: float = clampf((_time - rules.tether_attach_time) / maxf(drag_time, 0.001), 0.0, 1.0)
		if _pull >= 1.0:
			drag = 1.0
		return (way * pow(drag, rules.tether_drag_ease)).round()
	if _pull < 0.0:
		return Vector2.ZERO
	# Speeds up into the ring.
	return (way * pow(_pull, rules.tether_pull_ease)).round()


func advance(real_delta: float) -> void:
	if not _active:
		return
	_time += real_delta
	while _change_index < _changes.size() and _time >= _changes[_change_index]:
		_change_index += 1
	_update_reaction()
	# Y-sorted where the feet are now.
	position = _feet + _pull_offset()
	queue_redraw()


## Plays the pull-resist animation once the thread has caught the player.
func _update_reaction() -> void:
	if _reaction == null or _reaction.textures.is_empty() or _time < _rules.tether_attach_time:
		return
	var frame: int = _reaction.frame_at(_time - _rules.tether_attach_time)
	if frame == _reaction_frame:
		return
	if _reaction_frame < 0:
		Events.sound_requested.emit(&"tether_catch", _feet)
	_reaction_frame = frame
	var texture: Texture2D = _reaction.textures[frame]
	var top_left: Vector2 = _feet + _reaction.offset
	if _reaction.mirrored:
		# The feet stay where they are: mirror the frame around them.
		top_left.x = _feet.x - (texture.get_width() - 1.0) - _reaction.offset.x
	_load_frame(texture, top_left, _reaction.mirrored)


func _draw() -> void:
	if not _active or _rules.flicker_palettes.is_empty():
		return
	draw_set_transform(-global_position)
	var palette: PackedColorArray = _rules.flicker_palettes[_change_index % _rules.flicker_palettes.size()]
	if palette.is_empty():
		return
	var shift: Vector2 = Vector2(_shifts[_change_index - 1] if _change_index > 0 else 0, 0.0)
	var moved: Vector2 = _pull_offset()
	if _forced:
		_draw_tether(palette, moved)
	# From the moment the thread starts dragging them (or, without a
	# reaction, from the pull).
	if _pull > 0.0 or (_reaction != null and _time >= _rules.tether_attach_time):
		_draw_streak(palette, moved)
	var last: int = palette.size() - 1
	for i: int in _positions.size():
		var shade: int = clampi(floori(_brightness[i] * palette.size()), 0, last)
		draw_rect(Rect2(_origin + _positions[i] + shift + moved, Vector2.ONE), palette[shade])


## The thread from the ring to the body: shoots out first, then pulses with
## every change, thicker and brighter as it charges; it shortens as the body
## is reeled in.
func _draw_tether(palette: PackedColorArray, moved: Vector2) -> void:
	var rules: PortalRules = _rules
	var target: Vector2 = _body_center + moved
	var reach: float = clampf(_time / maxf(rules.tether_attach_time, 0.001), 0.0, 1.0)
	var tip: Vector2 = _anchor.lerp(target, reach).round()
	if tip.distance_to(_anchor) < 1.0:
		return
	var charge: float = clampf((_time - rules.tether_attach_time) / maxf(_flicker_time - rules.tether_attach_time, 0.001), 0.0, 1.0)
	if _pull >= 0.0:
		charge = 1.0
	# A pulse right after each change.
	var since_change: float = _time - (_changes[_change_index - 1] if _change_index > 0 else -INF)
	var pulse: bool = since_change < rules.tether_pulse_time
	var width: int = roundi(lerpf(rules.tether_width.x, rules.tether_width.y, charge)) + (1 if pulse else 0)
	var color: Color = palette[palette.size() - 1].lerp(Color.WHITE, rules.tether_brighten * charge + (0.3 if pulse else 0.0))
	var edge: Color = palette[maxi(palette.size() - 2, 0)]
	var along: Vector2 = tip - _anchor
	var normal: Vector2 = Vector2(-along.y, along.x).normalized()
	var steps: int = maxi(ceili(maxf(absf(along.x), absf(along.y))), 1)
	for step: int in steps + 1:
		var f: float = float(step) / steps
		# Crackles: one pixel to either side, moving along the thread.
		var wobble: float = roundf(sin(f * 23.0 - _time * 60.0) * rules.tether_wobble * sin(f * PI))
		var center: Vector2 = _anchor + along * f + normal * wobble
		for w: int in width:
			var side: float = w - (width - 1) * 0.5
			var shade: Color = color if absf(side) < 1.0 else edge
			draw_rect(Rect2((center + normal * side).round(), Vector2.ONE), shade)


## Dragged into the portal: afterimages of the body along the way it came,
## lighter and fainter toward the back (a streak of light in its colors; the
## shape is never stretched).
func _draw_streak(palette: PackedColorArray, moved: Vector2) -> void:
	var rules: PortalRules = _rules
	var travelled: float = moved.length()
	if travelled < 1.0:
		return
	var back: Vector2 = -moved / travelled
	var images: int = maxi(rules.tether_streak_images, 1)
	var spacing: float = minf(travelled, rules.tether_streak_length) / images
	var last: int = palette.size() - 1
	for k: int in range(images, 0, -1):
		var offset: Vector2 = (moved + back * spacing * k).round()
		var fade: float = float(k) / (images + 1)
		var alpha: float = 1.0 - fade
		var whiten: float = lerpf(0.35, 0.8, fade)
		for i: int in _positions.size():
			var shade: int = clampi(floori(_brightness[i] * palette.size()), 0, last)
			draw_rect(Rect2(_origin + _positions[i] + offset, Vector2.ONE), Color(palette[shade].lerp(Color.WHITE, whiten), alpha))


## When the palette changes: the interval shrinks from flicker_interval.x to
## flicker_interval.y over the effect; each change shifts the body sideways.
func _plan_changes() -> void:
	_changes.clear()
	_shifts.clear()
	var total: float = _flicker_time
	var interval: Vector2 = _rules.tether_flicker_interval if _forced else _rules.flicker_interval
	# Forced: the palette starts changing once the thread has caught them.
	var t: float = _rules.tether_attach_time if _forced else 0.0
	var side: int = 1 if randf() < 0.5 else -1
	while true:
		var progress: float = clampf(t / maxf(total, 0.001), 0.0, 1.0)
		t += maxf(lerpf(interval.x, interval.y, pow(progress, _rules.flicker_ease)), 0.01)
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
