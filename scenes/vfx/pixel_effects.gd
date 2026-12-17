class_name PixelEffects
extends Node2D
## Owns every short-lived visual effect: pixel particles (dust, fragments,
## sparks), ground cracks and damage numbers. Same pattern as the other managers: state in
## flat arrays, one loop per frame, everything drawn by this node (particles,
## above the characters) and by `ground_layer` (cracks, under them).
##
## Particles live in the isometric ground plane plus a height: they are drawn
## at (ground point - height), can fall, bounce once and rest on the ground.
## Every particle is a solid square snapped to the game's pixel grid, and
## fades in a few hard steps instead of smoothly, to match the pixel art.

## Group used by weapons and managers to find this node.
const GROUP: StringName = &"pixel_effects"
const MAX_PARTICLES: int = 4000
## Above this many live particles, new bursts emit half as many: when lots of
## things explode at once, each one gets subtler instead of the screen filling up.
const SOFT_PARTICLE_LIMIT: int = 1500
const MAX_CRACKS: int = 64
## Opacity steps while fading out.
const FADE_STEPS: float = 4.0
## Part of the fall speed kept after hitting the ground.
const BOUNCE: float = 0.35
## Ground friction for resting particles (1/s).
const GROUND_FRICTION: float = 8.0
## Different crack shapes generated per length.
const CRACK_VARIANTS: int = 6
## 3x5 pixel font for damage numbers: one string per digit, 5 rows of 3,
## "#" = lit pixel.
const DIGITS: Array[String] = [
	"####.##.##.####",
	".#.##..#..#.###",
	"###..#####..###",
	"###..####..####",
	"#.##.####..#..#",
	"####..###..####",
	"####..####.####",
	"###..#.#..#..#.",
	"####.#####.####",
	"####.####..####",
]

## Node drawn under the characters (cracks). Placed before World in the scene.
@export var ground_layer: Node2D

var count: int = 0
var crack_count: int = 0

var _ground: PackedVector2Array = PackedVector2Array()
var _velocity: PackedVector2Array = PackedVector2Array()
var _height: PackedFloat32Array = PackedFloat32Array()
var _rise: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _max_life: PackedFloat32Array = PackedFloat32Array()
var _gravity: PackedFloat32Array = PackedFloat32Array()
var _drag: PackedFloat32Array = PackedFloat32Array()
var _fade: PackedFloat32Array = PackedFloat32Array()
var _size: PackedInt32Array = PackedInt32Array()
var _color: PackedColorArray = PackedColorArray()

var _crack_at: PackedVector2Array = PackedVector2Array()
var _crack_life: PackedFloat32Array = PackedFloat32Array()
var _crack_max_life: PackedFloat32Array = PackedFloat32Array()
var _crack_color: PackedColorArray = PackedColorArray()
var _crack_texture: Array[Texture2D] = []
## Crack shapes: key (length, variant).
var _crack_shapes: Dictionary[Vector2i, Texture2D] = {}

var _number_at: PackedVector2Array = PackedVector2Array()
var _number_value: PackedInt32Array = PackedInt32Array()
var _number_age: PackedFloat32Array = PackedFloat32Array()
## Look of the numbers (from the last show_number call).
var _number_style: CombatFeedback

var _drawn_last_frame: bool = false
var _ground_drawn_last_frame: bool = false


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if ground_layer != null:
		ground_layer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		ground_layer.draw.connect(_draw_ground)


## Emits a burst at a ground point and height. `direction` (ground plane)
## aims the burst within the burst's spread; zero = all directions.
## A color with alpha > 0 in `color_override` replaces the burst's colors.
func emit(burst: ParticleBurst, at: Vector2, height: float, level: int,
		direction: Vector2 = Vector2.ZERO, color_override: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	if burst == null:
		return
	var amount: int = burst.random_count()
	if count > SOFT_PARTICLE_LIMIT:
		amount = ceili(amount / 2.0)
	amount = mini(amount, MAX_PARTICLES - count)
	var size: int = burst.size_at(level)
	var spread: float = deg_to_rad(burst.spread_degrees)
	var aimed: bool = not direction.is_zero_approx() and burst.spread_degrees < 180.0
	var base_angle: float = direction.angle()
	for k: int in amount:
		var angle: float = base_angle + randf_range(-spread, spread) if aimed else randf() * TAU
		var ground_speed: float = randf_range(burst.speed.x, burst.speed.y)
		var velocity: Vector2 = Vector2(cos(angle), sin(angle) * 0.5) * ground_speed
		var color: Color = color_override
		if color.a <= 0.0:
			color = burst.colors[randi() % burst.colors.size()] if not burst.colors.is_empty() else Color.WHITE
		var life: float = randf_range(burst.lifetime.x, burst.lifetime.y)
		var offset: Vector2 = Vector2.ZERO
		if burst.jitter > 0.0:
			offset = Vector2.from_angle(randf() * TAU) * randf() * burst.jitter
		_ground.append(at + Vector2(offset.x, 0.0))
		_velocity.append(velocity)
		_height.append(height + offset.y)
		_rise.append(randf_range(burst.lift.x, burst.lift.y))
		_life.append(life)
		_max_life.append(maxf(life, 0.001))
		_gravity.append(burst.gravity)
		_drag.append(burst.drag)
		_fade.append(burst.fade_fraction)
		_size.append(size)
		_color.append(color)
		count += 1


## Shows a damage number rising from a ground point. Past the style's limit,
## the oldest number gives way.
func show_number(at: Vector2, height: float, value: int, style: CombatFeedback) -> void:
	_number_style = style
	if _number_at.size() >= maxi(style.damage_number_limit, 1):
		_number_at.remove_at(0)
		_number_value.remove_at(0)
		_number_age.remove_at(0)
	# A little sideways scatter so numbers on the same enemy don't stack.
	_number_at.append(at + Vector2(randf_range(-4.0, 4.0), -height))
	_number_value.append(maxi(value, 0))
	_number_age.append(0.0)


## Leaves a crack on the ground that fades away after `lifetime` seconds.
func add_crack(at: Vector2, length: int, color: Color, lifetime: float) -> void:
	if crack_count >= MAX_CRACKS:
		_remove_crack(0)
	var key: Vector2i = Vector2i(maxi(length, 2), randi() % CRACK_VARIANTS)
	var texture: Texture2D = _crack_shapes.get(key, null)
	if texture == null:
		texture = _build_crack(key.x)
		_crack_shapes[key] = texture
	_crack_at.append(at)
	_crack_life.append(lifetime)
	_crack_max_life.append(maxf(lifetime, 0.001))
	_crack_color.append(color)
	_crack_texture.append(texture)
	crack_count += 1


func _process(delta: float) -> void:
	_update_particles(delta)
	_update_cracks(delta)
	_update_numbers(delta)
	if count > 0 or not _number_at.is_empty() or _drawn_last_frame:
		queue_redraw()
	if ground_layer != null and (crack_count > 0 or _ground_drawn_last_frame):
		ground_layer.queue_redraw()


func _update_particles(delta: float) -> void:
	var i: int = 0
	while i < count:
		_life[i] -= delta
		if _life[i] <= 0.0:
			_remove(i)
			continue
		var gravity: float = _gravity[i]
		_rise[i] -= gravity * delta
		var height: float = _height[i] + _rise[i] * delta
		var velocity: Vector2 = _velocity[i]
		if gravity > 0.0 and height <= 0.0:
			# Hit the ground: bounce once, then rest and slide to a stop.
			height = 0.0
			_rise[i] = -_rise[i] * BOUNCE if _rise[i] < -20.0 else 0.0
			velocity *= exp(-GROUND_FRICTION * delta)
		if _drag[i] > 0.0:
			velocity *= exp(-_drag[i] * delta)
		_velocity[i] = velocity
		_height[i] = height
		_ground[i] += velocity * delta
		i += 1


func _update_numbers(delta: float) -> void:
	if _number_at.is_empty():
		return
	var lifetime: float = _number_style.damage_number_lifetime
	var i: int = 0
	while i < _number_at.size():
		_number_age[i] += delta
		if _number_age[i] >= lifetime:
			_number_at.remove_at(i)
			_number_value.remove_at(i)
			_number_age.remove_at(i)
			continue
		i += 1


func _update_cracks(delta: float) -> void:
	var i: int = 0
	while i < crack_count:
		_crack_life[i] -= delta
		if _crack_life[i] <= 0.0:
			_remove_crack(i)
			continue
		i += 1


func _draw() -> void:
	_drawn_last_frame = count > 0 or not _number_at.is_empty()
	for i: int in count:
		var size: int = _size[i]
		var color: Color = _color[i]
		color.a *= _fade_alpha(_life[i], _max_life[i], _fade[i])
		if color.a <= 0.0:
			continue
		var at: Vector2 = _ground[i] - Vector2(size / 2.0, size / 2.0 + _height[i])
		draw_rect(Rect2(at.floor(), Vector2(size, size)), color)
	_draw_numbers()


## Numbers in the 3x5 pixel font with a 1 px shadow; they rise with an
## ease-out and fade in hard steps at the end.
func _draw_numbers() -> void:
	if _number_at.is_empty():
		return
	var style: CombatFeedback = _number_style
	for i: int in _number_at.size():
		var progress: float = _number_age[i] / style.damage_number_lifetime
		var rise: float = style.damage_number_rise * (1.0 - (1.0 - progress) * (1.0 - progress))
		var alpha: float = _fade_alpha(style.damage_number_lifetime - _number_age[i], style.damage_number_lifetime, 0.4)
		var text: String = str(_number_value[i])
		var width: int = text.length() * 4 - 1
		var origin: Vector2 = (_number_at[i] - Vector2(width / 2.0, rise + 5.0)).floor()
		var shadow: Color = style.damage_number_shadow
		shadow.a *= alpha
		var color: Color = style.damage_number_color
		color.a *= alpha
		_draw_digits(text, origin + Vector2.ONE, shadow)
		_draw_digits(text, origin, color)


func _draw_digits(text: String, origin: Vector2, color: Color) -> void:
	for c: int in text.length():
		var glyph: String = DIGITS[text.unicode_at(c) - 48]
		for pixel: int in glyph.length():
			if glyph[pixel] == "#":
				@warning_ignore("integer_division")
				draw_rect(Rect2(origin + Vector2(c * 4 + pixel % 3, pixel / 3), Vector2.ONE), color)


func _draw_ground() -> void:
	_ground_drawn_last_frame = crack_count > 0
	for i: int in crack_count:
		var color: Color = _crack_color[i]
		color.a *= _fade_alpha(_crack_life[i], _crack_max_life[i], 0.6)
		var texture: Texture2D = _crack_texture[i]
		ground_layer.draw_texture(texture, (_crack_at[i] - texture.get_size() / 2.0).floor(), color)


## Opacity at the end of a life, in hard steps (no smooth blending).
static func _fade_alpha(life: float, max_life: float, fade_fraction: float) -> float:
	if fade_fraction <= 0.0:
		return 1.0
	var remaining: float = clampf(life / (max_life * fade_fraction), 0.0, 1.0)
	return ceilf(remaining * FADE_STEPS) / FADE_STEPS


## A white crack shape (tinted when drawn): 3 or 4 branches leaving the
## center in a random walk, flattened like the isometric ground, with an
## occasional side branch.
func _build_crack(length: int) -> Texture2D:
	var width: int = length * 2 + 5
	var height: int = length + 5
	var image: Image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(width, height) / 2.0
	var branches: int = randi_range(3, 4)
	var first_angle: float = randf() * TAU
	for b: int in branches:
		var angle: float = first_angle + TAU * b / branches + randf_range(-0.4, 0.4)
		_walk_crack(image, center, angle, length)
	for dx: int in 2:
		for dy: int in 2:
			_set_crack_pixel(image, center + Vector2(dx - 1, dy - 1))
	return ImageTexture.create_from_image(image)


func _walk_crack(image: Image, from: Vector2, angle: float, steps: int) -> void:
	var at: Vector2 = from
	for step: int in steps:
		angle += randf_range(-0.5, 0.5)
		at += Vector2(cos(angle), sin(angle) * 0.5)
		_set_crack_pixel(image, at)
		@warning_ignore("integer_division")
		if step == steps / 2 and steps >= 4 and randf() < 0.5:
			@warning_ignore("integer_division")
			_walk_crack(image, at, angle + randf_range(0.6, 1.1) * (1.0 if randf() < 0.5 else -1.0), steps / 2)


static func _set_crack_pixel(image: Image, at: Vector2) -> void:
	var x: int = floori(at.x)
	var y: int = floori(at.y)
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, Color.WHITE)


## Removes particle i by moving the last one into its slot.
func _remove(index: int) -> void:
	var last: int = count - 1
	_ground[index] = _ground[last]
	_velocity[index] = _velocity[last]
	_height[index] = _height[last]
	_rise[index] = _rise[last]
	_life[index] = _life[last]
	_max_life[index] = _max_life[last]
	_gravity[index] = _gravity[last]
	_drag[index] = _drag[last]
	_fade[index] = _fade[last]
	_size[index] = _size[last]
	_color[index] = _color[last]
	_ground.resize(last)
	_velocity.resize(last)
	_height.resize(last)
	_rise.resize(last)
	_life.resize(last)
	_max_life.resize(last)
	_gravity.resize(last)
	_drag.resize(last)
	_fade.resize(last)
	_size.resize(last)
	_color.resize(last)
	count = last


func _remove_crack(index: int) -> void:
	var last: int = crack_count - 1
	_crack_at[index] = _crack_at[last]
	_crack_life[index] = _crack_life[last]
	_crack_max_life[index] = _crack_max_life[last]
	_crack_color[index] = _crack_color[last]
	_crack_texture[index] = _crack_texture[last]
	_crack_at.resize(last)
	_crack_life.resize(last)
	_crack_max_life.resize(last)
	_crack_color.resize(last)
	_crack_texture.resize(last)
	crack_count = last
