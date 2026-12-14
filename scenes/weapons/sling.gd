class_name Sling
extends Weapon
## Funda: hurls stones toward Weapon.attack_direction(). With more than one
## stone per attack they leave in a small fan. Stones fly up to `reach`, hit
## the first enemy they touch and may ricochet (`bounces`); the flight and
## hits are handled by the ProjectileManager.

## Angle between the stones of one attack, in degrees.
const SPREAD_DEGREES: float = 12.0
const STONE_COLOR: Color = Color(0.78, 0.76, 0.7)
const STONE_OUTLINE: Color = Color(0.16, 0.14, 0.12)

static var _stone_texture: ImageTexture

var _projectiles: ProjectileManager


func _ready() -> void:
	super()
	_projectiles = get_tree().get_first_node_in_group(ProjectileManager.GROUP)
	if _projectiles == null:
		push_error("Sling found no ProjectileManager")
	if _stone_texture == null:
		_stone_texture = _build_stone_texture()


func _attack(current: WeaponLevel) -> void:
	if _projectiles == null:
		return
	var direction: Vector2 = attack_direction()
	var origin: Vector2 = player.global_position
	var damage: float = damage_of(current)
	var first_angle: float = -deg_to_rad(SPREAD_DEGREES) * (current.amount - 1) / 2.0
	for stone: int in current.amount:
		var stone_direction: Vector2 = direction.rotated(first_angle + deg_to_rad(SPREAD_DEGREES) * stone)
		_projectiles.spawn(origin, stone_direction * current.speed, current.reach, damage,
				current.width / 2.0, current.bounces, _stone_texture)


## Placeholder stone: a small grey disc with a dark outline.
static func _build_stone_texture() -> ImageTexture:
	var size: int = 6
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(size, size) / 2.0
	for y: int in size:
		for x: int in size:
			var distance: float = Vector2(x + 0.5, y + 0.5).distance_to(center)
			if distance <= 2.0:
				image.set_pixel(x, y, STONE_COLOR.lightened(0.3) if x + y < size - 2 else STONE_COLOR)
			elif distance <= 3.0:
				image.set_pixel(x, y, STONE_OUTLINE)
	return ImageTexture.create_from_image(image)
