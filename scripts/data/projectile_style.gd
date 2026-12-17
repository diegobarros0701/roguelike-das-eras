class_name ProjectileStyle
extends Resource
## Look of a projectile weapon: the launch swing, the projectile in flight,
## its trail, impact, ricochet and max-level extras. Only visuals: nothing
## here changes damage, speed, range or timing of hits.
##
## Sizes are in game pixels. Arrays "by level" have one entry per weapon
## level; the last entry is used for higher levels.
## The projectile sprite is drawn by code (an irregular stone, pre-rendered in
## `spin_frames` rotations so the pixels stay on the grid).

@export_group("Launch swing")
## The sling is conjured beside the player (an "echo of time", never in her
## hand): it appears, swings, the stones leave and it fades away.
## Duration of the swing before the shot (s). 0 = no swing.
@export var swing_duration: float = 0.15
## How much of a turn the swing covers, ending at the shot direction.
@export var swing_arc_degrees: float = 300.0
## Swing ellipse (x wider than y: a flat circle seen from the isometric camera).
@export var swing_radius: Vector2 = Vector2(15.0, 5.0)
## Height of the conjured sling's center above the ground. Keep it equal to
## launch_height, so the stones leave from the sling.
@export var swing_height: float = 55.0
## Horizontal distance from the player to the sling's center, on the side of
## the shot. The stones leave from there.
@export var swing_side: float = 57.5
## Seconds the strap takes to unfurl when the sling appears.
@export var conjure_time: float = 0.04
## Seconds the empty sling takes to fade away after the shot.
@export var vanish_time: float = 0.1
## Small puff where the sling appears and where it vanishes.
@export var conjure_burst: ParticleBurst
@export var swing_knot_color: Color = Color(0.3, 0.2, 0.12)
## Fading blocks behind the stone during the swing.
@export var swing_tail: int = 5
## Angle between two blocks of the tail, in degrees.
@export var swing_tail_step_degrees: float = 24.0
@export var swing_strap_color: Color = Color(0.42, 0.28, 0.17)
@export var swing_tail_color: Color = Color(0.82, 0.78, 0.7, 0.8)

@export_group("Projectile")
## Stone diameter by level.
@export var size_by_level: PackedInt32Array = PackedInt32Array([4, 4, 5, 5, 6, 8])
## Light, mid and dark tone (light comes from the top left).
@export var colors: PackedColorArray = PackedColorArray([
	Color(0.8, 0.77, 0.7), Color(0.58, 0.55, 0.5), Color(0.36, 0.33, 0.3)])
@export var outline_color: Color = Color(0.16, 0.14, 0.12)
## Corners of the irregular outline.
@export var shape_points: int = 7
## 0 = round, 1 = very jagged.
@export_range(0.0, 0.8) var shape_irregularity: float = 0.3
## Pre-rendered rotations (more = smoother spin).
@export var spin_frames: int = 8
## Spin speed (turns per second).
@export var spin_turns_per_second: float = 2.5

@export_group("Flight")
## Height at launch (where the swing releases it); the throw comes down to
## flight_height by the end of its range.
@export var launch_height: float = 55.0
## Height above the ground point at hits and during ricochets.
@export var flight_height: float = 17.5
## Extra height at the middle of the throw.
@export var arc_height: float = 10.0
## Extra height at the middle of each ricochet hop.
@export var bounce_arc_height: float = 6.25
@export var shadow_color: Color = Color(0.0, 0.0, 0.0, 0.3)

@export_group("Trail")
## One trail particle every this many pixels of flight.
@export var trail_spacing: float = 7.5
@export var trail: ParticleBurst
## Trail color by ricochets done so far (cold to hot). The last one is
## reused after more ricochets.
@export var trail_heat_colors: PackedColorArray = PackedColorArray([
	Color(0.7, 0.67, 0.62), Color(0.8, 0.64, 0.38), Color(0.86, 0.5, 0.22), Color(0.93, 0.4, 0.15)])

@export_group("Impact")
## Pieces of the stone when it breaks.
@export var fragments: ParticleBurst
## Dust cloud when the stone breaks.
@export var dust: ParticleBurst

@export_group("Ricochet")
@export var sparks: ParticleBurst
## A little dust at each ricochet.
@export var ricochet_dust: ParticleBurst

@export_group("Max level")
## Ochre halo around the stone from this level on.
@export var glow_from_level: int = 6
@export var glow_color: Color = Color(0.86, 0.62, 0.25)
## Halo pulses per second.
@export var glow_pulse_speed: float = 3.0
## Crack on the ground where the stone breaks, from this level on.
@export var crack_from_level: int = 6
@export var crack_color: Color = Color(0.2, 0.14, 0.09, 0.85)
## Length of each crack branch (px).
@export var crack_length: int = 9
## Seconds until the crack disappears.
@export var crack_lifetime: float = 1.6
## Screen shake when the stone breaks, from this level on (0 = none).
@export var shake_from_level: int = 6
@export_range(0.0, 1.0) var shake_amount: float = 0.12

## Pre-rendered stone frames: key (size, frame, 1 if halo).
var _frames: Dictionary[Vector3i, Texture2D] = {}


func size_at(level: int) -> int:
	if size_by_level.is_empty():
		return 3
	return maxi(size_by_level[clampi(level - 1, 0, size_by_level.size() - 1)], 1)


func trail_color(ricochets_done: int) -> Color:
	if trail_heat_colors.is_empty():
		return Color.WHITE
	return trail_heat_colors[mini(ricochets_done, trail_heat_colors.size() - 1)]


## Stone texture for a level, turned according to its age (s).
func frame(level: int, age: float) -> Texture2D:
	return _frame(size_at(level), _frame_index(age), false)


## Halo texture (only the ring around the stone) matching frame().
func glow_frame(level: int, age: float) -> Texture2D:
	return _frame(size_at(level), _frame_index(age), true)


func _frame_index(age: float) -> int:
	var frames: int = maxi(spin_frames, 1)
	return posmod(int(age * spin_turns_per_second * frames), frames)


func _frame(size: int, index: int, glow: bool) -> Texture2D:
	var key: Vector3i = Vector3i(size, index, 1 if glow else 0)
	var texture: Texture2D = _frames.get(key, null)
	if texture == null:
		texture = _build_frame(size, index, glow)
		_frames[key] = texture
	return texture


## Rasterizes the stone outline rotated to frame `index`, pixel by pixel:
## inside pixels get a tone by how much they face the light, then a 1 px
## outline; the halo version only has the ring just outside the outline.
func _build_frame(size: int, index: int, glow: bool) -> Texture2D:
	var dim: int = size + 6
	var image: Image = Image.create(dim, dim, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(dim, dim) / 2.0
	var radius: float = size / 2.0 + 0.3
	# Same seed for every frame of a size: the same stone, turned.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7919 + size
	var corners: int = maxi(shape_points, 3)
	var turn: float = TAU * index / maxi(spin_frames, 1)
	var outline: PackedVector2Array = PackedVector2Array()
	for k: int in corners:
		var angle: float = TAU * k / corners + turn
		outline.append(center + Vector2.from_angle(angle) * radius * (1.0 - shape_irregularity * rng.randf()))

	# 0 = empty, 1 = stone, 2 = outline, 3 = halo.
	var cells: PackedInt32Array = PackedInt32Array()
	cells.resize(dim * dim)
	for y: int in dim:
		for x: int in dim:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), outline):
				cells[y * dim + x] = 1
	@warning_ignore("integer_division")
	var middle: int = dim / 2
	cells[middle * dim + middle] = 1  # tiny stones never vanish
	_grow(cells, dim, 1, 2)
	_grow(cells, dim, 2, 3)

	var light: Vector2 = Vector2(-1.0, -1.0).normalized()
	for y: int in dim:
		for x: int in dim:
			var cell: int = cells[y * dim + x]
			if glow:
				if cell == 3:
					image.set_pixel(x, y, glow_color)
				continue
			if cell == 2:
				image.set_pixel(x, y, outline_color)
			elif cell == 1:
				var facing: float = (Vector2(x + 0.5, y + 0.5) - center).dot(light) / radius
				image.set_pixel(x, y, _tone(facing))
	return ImageTexture.create_from_image(image)


func _tone(facing: float) -> Color:
	if colors.size() < 3:
		return colors[0] if not colors.is_empty() else Color.GRAY
	if facing > 0.3:
		return colors[0]
	if facing < -0.3:
		return colors[2]
	return colors[1]


## Marks with `mark` every empty cell next to (4 sides) a cell with `from`.
static func _grow(cells: PackedInt32Array, dim: int, from: int, mark: int) -> void:
	var source: PackedInt32Array = cells.duplicate()
	for y: int in dim:
		for x: int in dim:
			if source[y * dim + x] != 0:
				continue
			if (x > 0 and source[y * dim + x - 1] == from) \
					or (x < dim - 1 and source[y * dim + x + 1] == from) \
					or (y > 0 and source[(y - 1) * dim + x] == from) \
					or (y < dim - 1 and source[(y + 1) * dim + x] == from):
				cells[y * dim + x] = mark
