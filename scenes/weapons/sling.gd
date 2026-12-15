class_name Sling
extends Weapon
## Funda: hurls stones toward Weapon.attack_direction(). With more than one
## stone per attack they leave in a small fan. Stones fly up to `reach`, hit
## the first enemy they touch and may ricochet (`bounces`); the flight and
## hits are handled by the ProjectileManager.
##
## Each attack starts with a short swing around the player (the sling turning)
## and the stones leave when it ends. The look is in `style`.

## Angle between the stones of one attack, in degrees.
const SPREAD_DEGREES: float = 12.0

## Visuals of the swing, the stones and their effects.
@export var style: ProjectileStyle

var _projectiles: ProjectileManager
## Stats of the attack waiting for the swing to end (null = not swinging).
var _swing_stats: WeaponLevel
var _swing_left: float = 0.0
## Visual clock of the swing, advanced every frame for a smooth turn.
var _swing_elapsed: float = 0.0
var _swing_direction: Vector2 = Vector2.RIGHT
var _drawn_last_frame: bool = false


func _ready() -> void:
	super()
	_projectiles = get_tree().get_first_node_in_group(ProjectileManager.GROUP)
	if _projectiles == null:
		push_error("Sling found no ProjectileManager")
	if style == null:
		push_error("Sling has no style")


func _attack(current: WeaponLevel) -> void:
	if _projectiles == null:
		return
	if style == null or style.swing_duration <= 0.0:
		_launch(current)
		return
	_swing_stats = current
	_swing_left = style.swing_duration
	_swing_elapsed = 0.0
	_swing_direction = attack_direction()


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
		_launch(current)


func _launch(current: WeaponLevel) -> void:
	# Aim again at release: the target may have moved during the swing.
	var direction: Vector2 = attack_direction()
	var origin: Vector2 = player.global_position
	var damage: float = damage_of(current)
	var first_angle: float = -deg_to_rad(SPREAD_DEGREES) * (current.amount - 1) / 2.0
	for stone: int in current.amount:
		var stone_direction: Vector2 = direction.rotated(first_angle + deg_to_rad(SPREAD_DEGREES) * stone)
		_projectiles.spawn(origin, stone_direction * current.speed, current.reach, damage, data.knockback,
				current.width / 2.0, current.bounces, style, level)


func _process(delta: float) -> void:
	if _swing_stats != null:
		_swing_elapsed += delta
	if _swing_stats != null or _drawn_last_frame:
		queue_redraw()


## The swing, over the head: a strap from the center to the stone, which goes
## around a flat ellipse and ends pointing at the shot direction, with a few
## fading blocks behind it.
func _draw() -> void:
	_drawn_last_frame = _swing_stats != null
	if _swing_stats == null:
		return
	var progress: float = clampf(_swing_elapsed / style.swing_duration, 0.0, 1.0)
	var end_angle: float = _swing_direction.angle()
	var head_angle: float = end_angle - deg_to_rad(style.swing_arc_degrees) * (1.0 - progress)
	var hand: Vector2 = Vector2(0.0, -style.swing_height)
	var head: Vector2 = hand + _on_ellipse(head_angle)

	var tail_step: float = deg_to_rad(style.swing_tail_step_degrees)
	for k: int in range(style.swing_tail, 0, -1):
		var color: Color = style.swing_tail_color
		# Fades in hard steps toward the end of the tail.
		color.a *= ceilf((1.0 - float(k) / (style.swing_tail + 1)) * 3.0) / 3.0
		var point: Vector2 = hand + _on_ellipse(head_angle - tail_step * k)
		draw_rect(Rect2(point.floor(), Vector2.ONE), color)

	_draw_pixel_line(hand, head, style.swing_strap_color)
	var texture: Texture2D = style.frame(level, _swing_elapsed)
	draw_texture(texture, (head - texture.get_size() / 2.0).floor())


func _on_ellipse(angle: float) -> Vector2:
	return Vector2(cos(angle) * style.swing_radius.x, sin(angle) * style.swing_radius.y)


## A 1 px line on the pixel grid (one block per step of the longer axis).
func _draw_pixel_line(from: Vector2, to: Vector2, color: Color) -> void:
	var steps: int = maxi(ceili(maxf(absf(to.x - from.x), absf(to.y - from.y))), 1)
	for s: int in steps + 1:
		var point: Vector2 = from.lerp(to, float(s) / steps)
		draw_rect(Rect2(point.floor(), Vector2.ONE), color)
