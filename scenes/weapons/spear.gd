class_name Spear
extends Weapon
## Lança: a quick thrust in a straight line toward Weapon.attack_direction().
## Hits the first `pierce` enemies along the line, closest first.
## The thrust effect is a placeholder shape drawn in code.

## Height of the hands above the feet, where the thrust effect starts.
const HAND_HEIGHT: float = 22.5
## Duration of the thrust effect (out and back), in seconds.
const THRUST_TIME: float = 0.18
const THRUST_COLOR: Color = Color(1.0, 0.95, 0.8, 0.8)

var _thrust_left: float = 0.0
var _thrust_direction: Vector2 = Vector2.DOWN
var _thrust_reach: float = 0.0
var _thrust_width: float = 0.0


func _attack(current: WeaponLevel) -> void:
	var direction: Vector2 = attack_direction()
	var origin: Vector2 = player.global_position
	var hits: PackedInt32Array = enemies.query_line(origin, origin + direction * current.reach, current.width * 0.5)
	if hits.size() > current.pierce:
		hits.resize(current.pierce)
	enemies.apply_damage(hits, damage_of(current), direction, data.knockback)

	_thrust_left = THRUST_TIME
	_thrust_direction = direction
	_thrust_reach = current.reach
	_thrust_width = current.width
	queue_redraw()


func _process(delta: float) -> void:
	if _thrust_left <= 0.0:
		return
	_thrust_left = maxf(_thrust_left - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	if _thrust_left <= 0.0:
		return
	var progress: float = 1.0 - _thrust_left / THRUST_TIME
	var extension: float = sin(progress * PI)
	var base: Vector2 = Vector2(0.0, -HAND_HEIGHT)
	var tip: Vector2 = base + _thrust_direction * _thrust_reach * extension
	var side: Vector2 = _thrust_direction.orthogonal() * _thrust_width * 0.5 * extension
	var color: Color = THRUST_COLOR
	color.a *= 1.0 - progress * 0.5
	draw_colored_polygon(PackedVector2Array([base + side, tip, base - side]), color)
