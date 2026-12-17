class_name XpGemManager
extends Node2D
## Owns every XP gem on the ground, the same way EnemyManager owns enemies:
## gem state lives in flat arrays, gems are moved in one loop, and all of them
## are drawn by this single node (one small texture, batched by the GPU).
##
## Gems drop where an enemy dies, with a small hop: they jump up, bounce once
## and settle (only the drawing; the gem's ground point is where it counts).
## Once the player gets within the pickup radius, a gem flies to the player,
## speeding up, and is collected on contact.
##
## Gem limit (LevelingData.gem_limit): past it, a dying enemy's XP is added
## to the gem farthest from the player, which turns into a bigger gem. The XP
## on the ground always adds up to every enemy killed and not collected yet,
## so an effect that pulls in every gem gets all of it.

## Fallback when there are no rules.
const DEFAULT_GEM_LIMIT: int = 400

@export var target: Player
@export var rules: LevelingData
## Initial speed of a gem when it starts flying to the player (px/s).
@export var attract_speed: float = 50.0
## How fast a flying gem speeds up (px/s²).
@export var attract_acceleration: float = 1125.0
## Top speed of a flying gem (px/s); must be above the player's speed.
@export var max_speed: float = 600.0
## Upward speed of the drop hop (px/s) and the gravity that brings it down.
@export var hop_speed: float = 118.75
@export var hop_gravity: float = 700.0
## Part of the fall speed kept on the bounce.
@export var hop_bounce: float = 0.35
## Sideways scatter during the hop (px/s), so gems from one spot spread a bit.
@export var hop_scatter: float = 22.5
@export var gem_color: Color = Color("5ec8f2")
@export var gem_outline: Color = Color("1b3b6f")
## Gems worth at least this much XP (accumulated ones) are drawn bigger and in
## their own colors.
@export var big_gem_from_value: int = 5
@export var big_gem_color: Color = Color("f2c85e")
@export var big_gem_outline: Color = Color("6f4b1b")

var count: int = 0

var _positions: PackedVector2Array = PackedVector2Array()
var _values: PackedInt32Array = PackedInt32Array()
## 0 while resting on the ground; current speed once flying to the player.
var _speeds: PackedFloat32Array = PackedFloat32Array()
## Drop hop: height above the ground point, vertical speed, sideways drift.
var _heights: PackedFloat32Array = PackedFloat32Array()
var _rise: PackedFloat32Array = PackedFloat32Array()
var _drift: PackedVector2Array = PackedVector2Array()
var _texture: ImageTexture
var _texture_offset: Vector2 = Vector2.ZERO
var _big_texture: ImageTexture
var _big_texture_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	_texture = _build_texture(Vector2i(9, 11), gem_color, gem_outline)
	_big_texture = _build_texture(Vector2i(13, 15), big_gem_color, big_gem_outline)
	# Draw the gem slightly above its ground point, centered on it.
	_texture_offset = Vector2(-_texture.get_width() / 2.0, -_texture.get_height())
	_big_texture_offset = Vector2(-_big_texture.get_width() / 2.0, -_big_texture.get_height())
	Events.enemy_killed.connect(_on_enemy_killed)


## Most gems on the ground at once (see LevelingData.gem_limit).
func gem_limit() -> int:
	return maxi(rules.gem_limit if rules != null else DEFAULT_GEM_LIMIT, 1)


## XP of all the gems on the ground.
func total_value() -> int:
	var total: int = 0
	for value: int in _values:
		total += value
	return total


## Drops a gem worth `value` XP at a world position.
func spawn(at: Vector2, value: int) -> void:
	if value <= 0:
		return
	if count >= gem_limit():
		_values[_farthest_resting()] += value
		return
	_positions.append(at)
	_values.append(value)
	_speeds.append(0.0)
	_heights.append(0.0)
	_rise.append(hop_speed * randf_range(0.85, 1.15))
	var angle: float = randf() * TAU
	_drift.append(Vector2(cos(angle), sin(angle) * 0.5) * hop_scatter * randf())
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
		if _rise[i] != 0.0 or _heights[i] > 0.0:
			_hop(i, delta)
			gem += _drift[i] * delta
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
		var lift: Vector2 = Vector2(0.0, _heights[i])
		if _values[i] >= big_gem_from_value:
			draw_texture(_big_texture, (_positions[i] + _big_texture_offset - lift).floor())
		else:
			draw_texture(_texture, (_positions[i] + _texture_offset - lift).floor())


## Index of the gem farthest from the player that isn't already flying to
## them (any gem when all are flying).
func _farthest_resting() -> int:
	var from: Vector2 = target.global_position if target != null else Vector2.ZERO
	var best: int = 0
	var best_distance: float = -1.0
	for i: int in count:
		if _speeds[i] > 0.0:
			continue
		var distance: float = from.distance_squared_to(_positions[i])
		if distance > best_distance:
			best_distance = distance
			best = i
	return best


## Advances the drop hop of gem i: up, down, one bounce, rest.
func _hop(i: int, delta: float) -> void:
	_rise[i] -= hop_gravity * delta
	var height: float = _heights[i] + _rise[i] * delta
	if height <= 0.0:
		height = 0.0
		var fall: float = -_rise[i]
		_rise[i] = fall * hop_bounce if fall > hop_speed * 0.5 else 0.0
		if _rise[i] == 0.0:
			_drift[i] = Vector2.ZERO
	_heights[i] = height


func _on_enemy_killed(at: Vector2, data: EnemyData) -> void:
	spawn(at, data.xp_value)


## Removes gem i by moving the last gem into its slot.
func _remove(index: int) -> void:
	var last: int = count - 1
	_positions[index] = _positions[last]
	_values[index] = _values[last]
	_speeds[index] = _speeds[last]
	_heights[index] = _heights[last]
	_rise[index] = _rise[last]
	_drift[index] = _drift[last]
	_positions.resize(last)
	_heights.resize(last)
	_rise.resize(last)
	_drift.resize(last)
	_values.resize(last)
	_speeds.resize(last)
	count = last


## Placeholder gem: a diamond with a dark outline and a light highlight.
func _build_texture(size: Vector2i, color: Color, outline: Color) -> ImageTexture:
	var image: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(size) / 2.0
	for y: int in size.y:
		for x: int in size.x:
			var d: float = absf(x + 0.5 - center.x) / center.x + absf(y + 0.5 - center.y) / center.y
			if d <= 0.7:
				image.set_pixel(x, y, color.lightened(0.45) if x < center.x and y < center.y else color)
			elif d <= 1.0:
				image.set_pixel(x, y, outline)
	return ImageTexture.create_from_image(image)
