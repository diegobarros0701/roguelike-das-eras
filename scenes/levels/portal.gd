class_name Portal
extends Node2D
## Portal to the next era, drawn by code: an upright ring that spins in the
## destination era's colors, motes spiraling into it, and a dotted circle on
## the ground showing the protection zone (enemies can't enter it).
##
## It only draws: the EraDirector decides when it opens, checks when the
## player touches it and runs the deadline. The director also sets `pull`
## (the swirl speeds up while the portal drags or swallows the player) and
## `closing` (the ring collapses onto its center when it closes over them).

## Half size of the ring (px): narrower than tall, standing on the ground.
const RING_HALF_SIZE: Vector2 = Vector2(20.0, 32.5)
## Height of the ring's center above the portal's feet (px).
const RING_HEIGHT: float = 37.5
const RING_POINTS: int = 48
## Turns per second of the color pattern around the ring.
const SPIN_SPEED: float = 0.8
## Seconds for the ring to grow when it opens.
const OPEN_TIME: float = 0.35
const MOTE_COUNT: int = 22
const MOTE_LIFETIME: float = 0.9
## Motes start this far from the ring's center (px).
const MOTE_START_RADIUS: float = 57.5
## The zone edge is a dashed line: pixels per dash and per gap.
const ZONE_DASH: int = 6
const ZONE_GAP: int = 4
const ZONE_TURN_SPEED: float = 0.04
const ZONE_EDGE_ALPHA: float = 0.7
## Faint tint inside the zone.
const ZONE_FILL_ALPHA: float = 0.07

## Colors of the destination era (the ring alternates between them).
var colors: PackedColorArray = PackedColorArray([Color.WHITE])
## Radius of the protection zone (px), drawn on the ground.
var protection_radius: float = 64.0
## Node drawn under the characters, where the zone circle goes (may be null).
var ground_layer: Node2D
## 1 = normal; higher spins the ring and the motes faster.
var pull: float = 1.0
## 0 = normal size; 0.35 = 35% bigger (it swells when it swallows the player).
var swell: float = 0.0
## 0 = open; 1 = collapsed to a point (the zone stays until the portal is freed).
var closing: float = 0.0

var _age: float = 0.0
## Turns of the color pattern so far (accumulated, so changing `pull` never jumps).
var _spin: float = 0.0
var _mote_angle: PackedFloat32Array = PackedFloat32Array()
var _mote_age: PackedFloat32Array = PackedFloat32Array()
var _zone: ZoneRing


## The protection zone, drawn on the ground layer under the characters.
class ZoneRing:
	extends Node2D

	var portal: Portal

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var grow: float = clampf(portal._age / Portal.OPEN_TIME, 0.0, 1.0)
		var radius: float = portal.protection_radius * grow
		if radius < 1.0:
			return
		var fill: Color = portal.colors[0]
		fill.a = Portal.ZONE_FILL_ALPHA
		draw_circle(Vector2.ZERO, radius, fill)
		# One step per pixel of the circumference; dashes and gaps alternate,
		# each dash in the next color, and the pattern turns slowly.
		var steps: int = maxi(ceili(TAU * radius), 1)
		var period: int = Portal.ZONE_DASH + Portal.ZONE_GAP
		var turn: int = floori(portal._age * Portal.ZONE_TURN_SPEED * steps)
		for i: int in steps:
			var place: int = posmod(i + turn, steps)
			if place % period >= Portal.ZONE_DASH:
				continue
			var color: Color = portal.colors[floori(float(place) / period) % portal.colors.size()]
			color.a = Portal.ZONE_EDGE_ALPHA
			var point: Vector2 = (Vector2.from_angle(TAU * i / steps) * radius).floor()
			draw_rect(Rect2(point, Vector2.ONE), color)


func _ready() -> void:
	for i: int in MOTE_COUNT:
		_mote_angle.append(randf() * TAU)
		# Spread the start so the motes don't arrive all together.
		_mote_age.append(MOTE_LIFETIME * i / MOTE_COUNT)
	if ground_layer != null:
		_zone = ZoneRing.new()
		_zone.portal = self
		ground_layer.add_child(_zone)
		_zone.global_position = global_position


func _exit_tree() -> void:
	if _zone != null and is_instance_valid(_zone):
		_zone.queue_free()


func _process(delta: float) -> void:
	_age += delta
	_spin += delta * SPIN_SPEED * pull
	for i: int in MOTE_COUNT:
		_mote_age[i] += delta * pull
		if _mote_age[i] >= MOTE_LIFETIME:
			_mote_age[i] -= MOTE_LIFETIME
			_mote_angle[i] = randf() * TAU
	queue_redraw()


func _draw() -> void:
	var grow: float = clampf(_age / OPEN_TIME, 0.0, 1.0) * (1.0 - closing) * (1.0 + swell)
	if grow <= 0.0:
		return
	var center: Vector2 = Vector2(0.0, -RING_HEIGHT)
	var half: Vector2 = RING_HALF_SIZE * grow

	# Glow on the ground under the portal.
	var glow: Color = colors[0]
	glow.a = 0.25
	draw_rect(Rect2(Vector2(-half.x, -1.0).floor(), Vector2(half.x * 2.0, 2.0).floor()), glow)

	# Dark inside, tinted by the era.
	var inner: Color = colors[colors.size() - 1].darkened(0.75)
	inner.a = 0.85
	var inside: PackedVector2Array = PackedVector2Array()
	for i: int in RING_POINTS:
		var angle: float = TAU * i / RING_POINTS
		inside.append((center + Vector2(cos(angle) * half.x, sin(angle) * half.y)).floor())
	if grow > 0.2:
		draw_colored_polygon(inside, inner)

	# Motes spiraling in toward the center.
	for i: int in MOTE_COUNT:
		var progress: float = _mote_age[i] / MOTE_LIFETIME
		var radius: float = MOTE_START_RADIUS * (1.0 - progress) * grow
		var angle: float = _mote_angle[i] + progress * PI * 1.5
		var point: Vector2 = center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.8)
		var mote_color: Color = colors[i % colors.size()]
		# Fades in steps as it reaches the ring (never a smooth fade).
		mote_color.a = 1.0 if progress < 0.6 else 0.5
		draw_rect(Rect2(point.floor(), Vector2.ONE), mote_color)

	# The ring: colors run around it, so it reads as spinning.
	var spin: float = _spin
	for i: int in RING_POINTS:
		var angle: float = TAU * i / RING_POINTS
		var point: Vector2 = center + Vector2(cos(angle) * half.x, sin(angle) * half.y)
		var band: int = int(floorf(float(i) / RING_POINTS * 4.0 + spin * 4.0))
		var color: Color = colors[posmod(band, colors.size())]
		draw_rect(Rect2(point.floor() - Vector2.ONE, Vector2(2.0, 2.0)), color)
