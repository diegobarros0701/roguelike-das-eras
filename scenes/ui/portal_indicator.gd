class_name PortalIndicator
extends Control
## While the portal is open (during its deadline) and off screen, an arrow at
## the screen edge points to it, in the destination era's portal colors,
## drawn in game pixels (rasterized at any angle, never a turned sprite). It
## pulses (brightens and nudges toward the portal) faster and faster as the
## deadline runs out, and hides when the portal comes on screen. Numbers in
## PortalRules "Indicator".

## Fades and the nudge go in this many steps, never smoothly.
const PULSE_STEPS: float = 3.0
## The portal counts as on screen when any of this box around its feet is.
const PORTAL_BOX: Rect2 = Rect2(-22.5, -Portal.RING_HEIGHT - 35.0, 45.0, Portal.RING_HEIGHT + 40.0)

@export var rules: PortalRules

var _open: bool = false
var _portal_at: Vector2 = Vector2.ZERO
var _colors: PackedColorArray = PackedColorArray([Color.WHITE])
var _deadline_total: float = 0.0
var _deadline_left: float = 0.0
## Pulses so far (the fraction is where in the current one).
var _pulse: float = 0.0
## The arrow: tip, unit direction to the portal; shown only off screen.
var _tip: Vector2 = Vector2.ZERO
var _direction: Vector2 = Vector2.RIGHT
var _showing: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Events.portal_opened.connect(_on_portal_opened)
	Events.portal_countdown.connect(_on_portal_countdown)
	Events.portal_closed.connect(_close)
	set_process(false)


func _on_portal_opened(at: Vector2, _radius: float, colors: PackedColorArray) -> void:
	_open = true
	_portal_at = at
	if not colors.is_empty():
		_colors = colors
	_deadline_total = 0.0
	_pulse = 0.0
	set_process(true)


func _on_portal_countdown(seconds_left: float) -> void:
	if seconds_left < 0.0:
		# The deadline is over (the portal is taking the player).
		_close()
		return
	_deadline_total = maxf(_deadline_total, seconds_left)
	_deadline_left = seconds_left


func _close() -> void:
	_open = false
	_showing = false
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	if rules == null or not _open:
		return
	var view: Vector2 = get_viewport_rect().size
	var to_screen: Transform2D = get_viewport().get_canvas_transform()
	var box: Rect2 = Rect2(to_screen * (_portal_at + PORTAL_BOX.position), PORTAL_BOX.size * to_screen.get_scale())
	_showing = not Rect2(Vector2.ZERO, view).intersects(box)
	if _showing:
		var progress: float = 1.0 - _deadline_left / maxf(_deadline_total, 0.001)
		var interval: float = lerpf(rules.indicator_pulse_interval.x, rules.indicator_pulse_interval.y, clampf(progress, 0.0, 1.0))
		_pulse += delta / maxf(interval, 0.01)
		_place(to_screen * (_portal_at + Vector2(0.0, -Portal.RING_HEIGHT)), view)
	queue_redraw()


## The tip on the edge of the screen (inset by the margins), on the line from
## the screen's center to the portal.
func _place(portal: Vector2, view: Vector2) -> void:
	var center: Vector2 = view * 0.5
	var way: Vector2 = portal - center
	if way.length() < 1.0:
		return
	_direction = way.normalized()
	var low: Vector2 = Vector2(rules.indicator_margin, rules.indicator_top_margin) - center
	var high: Vector2 = view - Vector2.ONE * rules.indicator_margin - center
	var reach: float = INF
	if _direction.x > 0.0:
		reach = minf(reach, high.x / _direction.x)
	elif _direction.x < 0.0:
		reach = minf(reach, low.x / _direction.x)
	if _direction.y > 0.0:
		reach = minf(reach, high.y / _direction.y)
	elif _direction.y < 0.0:
		reach = minf(reach, low.y / _direction.y)
	_tip = (center + _direction * maxf(reach, 0.0)).round()


func _draw() -> void:
	if not _showing or rules == null:
		return
	# Peak right at the start of each pulse, then back in steps.
	var glow: float = ceilf((1.0 - fmod(_pulse, 1.0)) * PULSE_STEPS) / PULSE_STEPS
	glow = glow if glow >= 1.0 else glow * 0.5
	var tip: Vector2 = _tip + (_direction * rules.indicator_pulse_nudge * glow).round()
	var side: Vector2 = Vector2(-_direction.y, _direction.x)
	var base: Vector2 = tip - _direction * rules.indicator_length
	var corner_a: Vector2 = base + side * rules.indicator_half_width
	var corner_b: Vector2 = base - side * rules.indicator_half_width
	var fill: Color = _colors[0].lerp(Color.WHITE, rules.indicator_pulse_brighten * glow)
	var spine: Color = _colors[1 % _colors.size()].lerp(Color.WHITE, rules.indicator_pulse_brighten * glow)
	var top_left: Vector2i = Vector2i(tip.min(corner_a).min(corner_b).floor()) - Vector2i.ONE * 2
	var bottom_right: Vector2i = Vector2i(tip.max(corner_a).max(corner_b).ceil()) + Vector2i.ONE * 2
	for y: int in range(top_left.y, bottom_right.y + 1):
		for x: int in range(top_left.x, bottom_right.x + 1):
			var cell: Vector2 = Vector2(x, y)
			if _inside(cell, tip, corner_a, corner_b):
				var across: float = absf((cell + Vector2(0.5, 0.5) - tip).dot(side))
				draw_rect(Rect2(cell, Vector2.ONE), spine if across < 1.0 else fill)
			elif _inside(cell + Vector2.LEFT, tip, corner_a, corner_b) or _inside(cell + Vector2.RIGHT, tip, corner_a, corner_b) \
					or _inside(cell + Vector2.UP, tip, corner_a, corner_b) or _inside(cell + Vector2.DOWN, tip, corner_a, corner_b):
				draw_rect(Rect2(cell, Vector2.ONE), rules.indicator_outline)


## Whether the pixel at `cell` (its center) is inside the triangle.
static func _inside(cell: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var point: Vector2 = cell + Vector2(0.5, 0.5)
	var d1: float = (point - b).cross(a - b)
	var d2: float = (point - c).cross(b - c)
	var d3: float = (point - a).cross(c - a)
	var negative: bool = d1 < 0.0 or d2 < 0.0 or d3 < 0.0
	var positive: bool = d1 > 0.0 or d2 > 0.0 or d3 > 0.0
	return not (negative and positive)
