class_name Directions
extends RefCounted
## Facing directions used by the sprites, named as in the PixelLab export.
## This is the single place that defines how many directions the game uses:
## to use only the 4 diagonals, for example, remove the others from ACTIVE.

## Screen angle of each direction, in degrees (0 = right, 90 = down).
const ANGLES_DEGREES: Dictionary[StringName, float] = {
	&"east": 0.0,
	&"south-east": 45.0,
	&"south": 90.0,
	&"south-west": 135.0,
	&"west": 180.0,
	&"north-west": 225.0,
	&"north": 270.0,
	&"north-east": 315.0,
}

## Directions the game actually uses.
const ACTIVE: Array[StringName] = [
	&"south", &"south-east", &"east", &"north-east",
	&"north", &"north-west", &"west", &"south-west",
]

const DEFAULT: StringName = &"south"


## Slices of the full turn in the lookup table (half a degree each): finer
## than any difference between neighboring directions.
const TABLE_SLICES: int = 720

## Active direction closest to the middle of each slice of the turn, built on
## first use, so from_vector is a table read instead of a search.
static var _table: Array[StringName] = []


## Returns the active direction closest to the given screen-space vector.
static func from_vector(vector: Vector2) -> StringName:
	if vector.is_zero_approx():
		return DEFAULT
	if _table.is_empty():
		_build_table()
	var turn: float = fposmod(vector.angle(), TAU) / TAU
	return _table[mini(int(turn * TABLE_SLICES), TABLE_SLICES - 1)]


static func _build_table() -> void:
	_table.resize(TABLE_SLICES)
	for slice: int in TABLE_SLICES:
		var angle: float = (slice + 0.5) / TABLE_SLICES * TAU
		var best: StringName = DEFAULT
		var best_distance: float = INF
		for direction: StringName in ACTIVE:
			var distance: float = absf(angle_difference(angle, deg_to_rad(ANGLES_DEGREES[direction])))
			if distance < best_distance:
				best_distance = distance
				best = direction
		_table[slice] = best
