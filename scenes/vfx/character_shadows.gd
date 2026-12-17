class_name CharacterShadows
extends Node2D
## Shadows of the characters on the ground: a dithered dark ellipse under each
## enemy (living or still playing its death) and under the player. Lives in
## GroundEffects, so it is drawn under every character. One texture per size,
## made once; each frame draws one copy per character, at the interpolated
## position (the same one the sprites are drawn at).

@export var style: ShadowStyle
@export var enemies: EnemyManager
@export var player: Player

const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _textures: Dictionary[int, ImageTexture] = {}
var _player_previous: Vector2 = Vector2.ZERO
var _player_current: Vector2 = Vector2.ZERO


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# After the player moved in this physics step.
	process_physics_priority = 100
	if player != null:
		_player_current = player.global_position
		_player_previous = _player_current
	if style == null:
		push_error("CharacterShadows needs a style")
		set_process(false)
		set_physics_process(false)


func _physics_process(_delta: float) -> void:
	if player != null:
		_player_previous = _player_current
		_player_current = player.global_position


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var fraction: float = Engine.get_physics_interpolation_fraction()
	var origin: Vector2 = global_position - style.offset
	if enemies != null:
		for visual: Enemy in enemies.visuals():
			_draw_enemy(visual, fraction, origin)
		for visual: Enemy in enemies.dying_visuals():
			_draw_enemy(visual, fraction, origin)
	if player != null and player.shows_body() and player.data != null:
		_draw_at(_player_previous.lerp(_player_current, fraction) - origin, player.data.shadow_radius)


func _draw_enemy(visual: Enemy, fraction: float, origin: Vector2) -> void:
	if visual.visible:
		_draw_at(visual.shadow_position(fraction) - origin, visual.shadow_radius() * style.enemy_radius_scale)


func _draw_at(center: Vector2, radius: float) -> void:
	var half_width: int = roundi(radius)
	if half_width < 1:
		return
	var texture: ImageTexture = _textures.get(half_width)
	if texture == null:
		texture = _make_texture(half_width)
		_textures[half_width] = texture
	draw_texture(texture, center - texture.get_size() * 0.5)


## Dithered ellipse, `half_width` px across to each side and half as tall.
func _make_texture(half_width: int) -> ImageTexture:
	var half_height: float = half_width * 0.5
	var width: int = half_width * 2 + 1
	var height: int = int(ceilf(half_height)) * 2 + 1
	var image: Image = Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	var threshold: int = roundi(clampf(style.density, 0.0, 1.0) * 16.0)
	var center: Vector2 = Vector2((width - 1) * 0.5, (height - 1) * 0.5)
	for y: int in height:
		for x: int in width:
			var dx: float = (x - center.x) / (half_width + 0.5)
			var dy: float = (y - center.y) / (half_height + 0.5)
			if dx * dx + dy * dy > 1.0:
				continue
			if BAYER[(y % 4) * 4 + (x % 4)] < threshold:
				image.set_pixel(x, y, style.color)
	return ImageTexture.create_from_image(image)
