class_name Sling
extends Weapon
## Funda: hurls stones toward Weapon.attack_direction(). With more than one
## stone per attack they leave in a small fan. Stones fly up to `reach`, hit
## the first enemy they touch and may ricochet (`bounces`); the flight and
## hits are handled by the ProjectileManager.
##
## Each attack conjures a sling beside the player, on the side of the shot
## (abilities are "echoes of time", never held in her hand): it appears,
## swings, the stones leave from it when the swing ends and it fades away.
## The look is in `style`.

## Angle between the stones of one attack, in degrees.
const SPREAD_DEGREES: float = 12.0

## Visuals of the swing, the stones and their effects.
@export var style: ProjectileStyle

var _projectiles: ProjectileManager
var _effects: PixelEffects
## Stats of the attack waiting for the swing to end (null = not swinging).
var _swing_stats: WeaponLevel
var _swing_left: float = 0.0
## Visual clock of the swing, advanced every frame for a smooth turn.
var _swing_elapsed: float = 0.0
var _swing_direction: Vector2 = Vector2.RIGHT
## Center of the conjured sling on the ground, relative to the player.
var _sling_offset: Vector2 = Vector2.ZERO
## Seconds left of the fade after the shot (0 = no empty sling showing).
var _vanish_left: float = 0.0
var _drawn_last_frame: bool = false


func _ready() -> void:
	super()
	_projectiles = get_tree().get_first_node_in_group(ProjectileManager.GROUP)
	if _projectiles == null:
		push_error("Sling found no ProjectileManager")
	if style == null:
		push_error("Sling has no style")
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)


func _attack(current: WeaponLevel) -> void:
	if _projectiles == null:
		return
	if style == null or style.swing_duration <= 0.0:
		_launch(current, attack_direction())
		return
	_swing_stats = current
	_swing_left = style.swing_duration
	_swing_elapsed = 0.0
	_vanish_left = 0.0
	# The direction is read once, here: the stones leave the end of the swing
	# in this direction, whatever the aim does meanwhile.
	_swing_direction = attack_direction()
	var side: float = 1.0 if _swing_direction.x >= 0.0 else -1.0
	_sling_offset = Vector2(style.swing_side * side, 0.0)
	_puff()


func _physics_process(delta: float) -> void:
	super(delta)
	if _swing_stats == null:
		return
	_swing_left -= delta
	if _swing_left > 0.0:
		return
	var current: WeaponLevel = _swing_stats
	_swing_stats = null
	if player.is_alive():
		_launch(current, _swing_direction)
	_vanish_left = style.vanish_time
	if _vanish_left <= 0.0:
		_puff()


func _launch(current: WeaponLevel, direction: Vector2) -> void:
	var origin: Vector2 = player.global_position + _sling_offset
	var damage: float = damage_of(current)
	var first_angle: float = -deg_to_rad(SPREAD_DEGREES) * (current.amount - 1) / 2.0
	for stone: int in current.amount:
		var stone_direction: Vector2 = direction.rotated(first_angle + deg_to_rad(SPREAD_DEGREES) * stone)
		_projectiles.spawn(origin, stone_direction * current.speed, current.reach, damage, data.knockback,
				current.width / 2.0, current.bounces, style, level)


func _process(delta: float) -> void:
	if _swing_stats != null:
		_swing_elapsed += delta
	elif _vanish_left > 0.0:
		_vanish_left -= delta
		if _vanish_left <= 0.0:
			_puff()
	if _swing_stats != null or _vanish_left > 0.0 or _drawn_last_frame:
		queue_redraw()


## The conjured sling beside the player: a knot floating in the air and a
## strap to the stone, which goes around a flat ellipse and ends pointing at
## the shot direction, with a few fading blocks behind it. Nothing connects it
## to the player. It unfurls when it appears and shrinks back, empty, after
## the shot.
func _draw() -> void:
	var swinging: bool = _swing_stats != null
	var vanishing: bool = not swinging and _vanish_left > 0.0
	_drawn_last_frame = swinging or vanishing
	if not swinging and not vanishing:
		return
	var knot: Vector2 = _sling_offset + Vector2(0.0, -style.swing_height)
	var end_angle: float = _swing_direction.angle()
	# How much of the strap is out: unfurls at the start, shrinks at the end.
	var reach: float = 1.0
	var alpha: float = 1.0
	var head_angle: float = end_angle
	if swinging:
		var progress: float = clampf(_swing_elapsed / style.swing_duration, 0.0, 1.0)
		head_angle = end_angle - deg_to_rad(style.swing_arc_degrees) * (1.0 - progress)
		if style.conjure_time > 0.0:
			reach = clampf(_swing_elapsed / style.conjure_time, 0.0, 1.0)
	else:
		var left: float = clampf(_vanish_left / maxf(style.vanish_time, 0.001), 0.0, 1.0)
		reach = left
		# Fades in hard steps, never smoothly.
		alpha = ceilf(left * 3.0) / 3.0
	var head: Vector2 = knot + _on_ellipse(head_angle) * reach

	if swinging:
		var tail_step: float = deg_to_rad(style.swing_tail_step_degrees)
		for k: int in range(style.swing_tail, 0, -1):
			var color: Color = style.swing_tail_color
			# Fades in hard steps toward the end of the tail.
			color.a *= ceilf((1.0 - float(k) / (style.swing_tail + 1)) * 3.0) / 3.0
			var point: Vector2 = knot + _on_ellipse(head_angle - tail_step * k) * reach
			draw_rect(Rect2(point.floor(), Vector2.ONE), color)

	var strap: Color = style.swing_strap_color
	strap.a *= alpha
	_draw_pixel_line(knot, head, strap)
	var knot_color: Color = style.swing_knot_color
	knot_color.a *= alpha
	draw_rect(Rect2(knot.floor() - Vector2.ONE, Vector2(2.0, 2.0)), knot_color)
	if swinging:
		var texture: Texture2D = style.frame(level, _swing_elapsed)
		draw_texture(texture, (head - texture.get_size() / 2.0).floor())
	else:
		# The empty pouch.
		draw_rect(Rect2(head.floor() - Vector2.ONE, Vector2(2.0, 2.0)), strap)


## The small puff where the sling appears or vanishes.
func _puff() -> void:
	if _effects == null or style.conjure_burst == null:
		return
	_effects.emit(style.conjure_burst, player.global_position + _sling_offset, style.swing_height, level)


func _on_ellipse(angle: float) -> Vector2:
	return Vector2(cos(angle) * style.swing_radius.x, sin(angle) * style.swing_radius.y)


## A 1 px line on the pixel grid (one block per step of the longer axis).
func _draw_pixel_line(from: Vector2, to: Vector2, color: Color) -> void:
	var steps: int = maxi(ceili(maxf(absf(to.x - from.x), absf(to.y - from.y))), 1)
	for s: int in steps + 1:
		var point: Vector2 = from.lerp(to, float(s) / steps)
		draw_rect(Rect2(point.floor(), Vector2.ONE), color)
