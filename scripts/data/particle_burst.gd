class_name ParticleBurst
extends Resource
## One burst of pixel particles (dust, fragments, sparks...), emitted by
## PixelEffects.emit(). Only visuals. Ranges are Vector2(min, max); a value is
## picked at random in the range for each particle. Distances in game pixels.

## How many particles per burst (random between the two).
@export var count_min: int = 4
@export var count_max: int = 6
## Square size of each particle in game pixels, one entry per weapon level
## (the last entry is used for higher levels).
@export var size_by_level: PackedInt32Array = PackedInt32Array([1])
## Each particle takes one of these colors at random.
@export var colors: PackedColorArray = PackedColorArray([Color.WHITE])
## Speed along the ground (px/s). Vertical ground speed is halved, so a burst
## spreads like a flat circle in the isometric view.
@export var speed: Vector2 = Vector2(20.0, 40.0)
## Random offset from the emission point (px), so particles don't line up.
@export var jitter: float = 0.0
## Initial upward speed (px/s).
@export var lift: Vector2 = Vector2(0.0, 0.0)
## Seconds each particle lives.
@export var lifetime: Vector2 = Vector2(0.3, 0.5)
## Pulls particles down (px/s²). Negative values make them rise (dust).
## With positive gravity, particles bounce once on the ground and rest.
@export var gravity: float = 0.0
## How fast the ground speed slows down (1/s).
@export var drag: float = 0.0
## Half-angle of the cone around the burst direction, in degrees.
## 180 = all directions. Without a direction, always all directions.
@export_range(0.0, 180.0) var spread_degrees: float = 180.0
## Fraction of the lifetime (from the end) during which the particle fades.
@export_range(0.0, 1.0) var fade_fraction: float = 0.5


func size_at(level: int) -> int:
	if size_by_level.is_empty():
		return 1
	return maxi(size_by_level[clampi(level - 1, 0, size_by_level.size() - 1)], 1)


func random_count() -> int:
	return randi_range(count_min, maxi(count_max, count_min))
