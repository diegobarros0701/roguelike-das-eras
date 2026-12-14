class_name XpGemManager
extends Node2D
## Owns every XP gem on the ground, the same way EnemyManager owns enemies:
## gem state lives in flat arrays, gems are moved in one loop, and all of them
## are drawn by this single node (one small texture, batched by the GPU).
##
## Gems drop where an enemy dies. Once the player gets within the pickup
## radius, a gem flies to the player, speeding up, and is collected on contact.

## Above this many gems on the ground, new XP is added to an existing gem.
const MAX_GEMS: int = 3000

@export var target: Player
## Initial speed of a gem when it starts flying to the player (px/s).
@export var attract_speed: float = 40.0
## How fast a flying gem speeds up (px/s²).
@export var attract_acceleration: float = 900.0
## Top speed of a flying gem (px/s); must be above the player's speed.
@export var max_speed: float = 480.0
@export var gem_color: Color = Color("5ec8f2")
@export var gem_outline: Color = Color("1b3b6f")

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _values: PackedInt32Array = PackedInt32Array()
## 0 while resting on the ground; current speed once flying to the player.
var _speeds: PackedFloat32Array = PackedFloat32Array()
var _texture: ImageTexture
var _texture_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	_texture = _build_texture()
	# Draw the gem slightly above its ground point, centered on it.
	_texture_offset = Vector2(-_texture.get_width() / 2.0, -_texture.get_height())
	Events.enemy_killed.connect(_on_enemy_killed)


## Drops a gem worth `value` XP at a world position.
func spawn(at: Vector2, value: int) -> void:
	if value <= 0:
		return
	if count >= MAX_GEMS:
		_values[randi() % count] += value
		return
	_positions.append(at)
	_values.append(value)
	_speeds.append(0.0)
	count += 1


func _process(delta: float) -> void:
	if count == 0 or target == null or not target.is_alive():
		return
	var target_position: Vector2 = target.global_position
	var magnet_radius: float = target.pickup_radius()
	var collect_radius: float = target.data.body_radius + 4.0
	var gained: int = 0

	var i: int = 0
	while i < count:
		var gem: Vector2 = _positions[i]
		var to_target: Vector2 = target_position - gem
		var distance: float = to_target.length()
		var speed: float = _speeds[i]
		if speed == 0.0 and distance <= magnet_radius:
			speed = attract_speed
		if speed > 0.0 and distance > 0.001:
			speed = minf(speed + attract_acceleration * delta, max_speed)
			gem += to_target / distance * minf(speed * delta, distance)
			distance = gem.distance_to(target_position)
		if distance <= collect_radius:
			gained += _values[i]
			_remove(i)
			continue
		_positions[i] = gem
		_speeds[i] = speed
		i += 1

	if gained > 0:
		Events.xp_collected.emit(gained)
	queue_redraw()


func _draw() -> void:
	for i: int in count:
		draw_texture(_texture, _positions[i] + _texture_offset)


func _on_enemy_killed(at: Vector2, data: EnemyData) -> void:
	spawn(at, data.xp_value)


## Removes gem i by moving the last gem into its slot.
func _remove(index: int) -> void:
	var last: int = count - 1
	_positions[index] = _positions[last]
	_values[index] = _values[last]
	_speeds[index] = _speeds[last]
	_positions.resize(last)
	_values.resize(last)
	_speeds.resize(last)
	count = last


## Placeholder gem: a small diamond with a dark outline and a light highlight.
func _build_texture() -> ImageTexture:
	var size: Vector2i = Vector2i(7, 9)
	var image: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(size) / 2.0
	for y: int in size.y:
		for x: int in size.x:
			var d: float = absf(x + 0.5 - center.x) / center.x + absf(y + 0.5 - center.y) / center.y
			if d <= 0.7:
				image.set_pixel(x, y, gem_color.lightened(0.45) if x < center.x and y < center.y else gem_color)
			elif d <= 1.0:
				image.set_pixel(x, y, gem_outline)
	return ImageTexture.create_from_image(image)
