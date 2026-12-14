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


## Returns the active direction closest to the given screen-space vector.
static func from_vector(vector: Vector2) -> StringName:
	if vector.is_zero_approx():
		return DEFAULT
	var angle: float = vector.angle()
	var best: StringName = DEFAULT
	var best_distance: float = INF
	for direction: StringName in ACTIVE:
		var distance: float = absf(angle_difference(angle, deg_to_rad(ANGLES_DEGREES[direction])))
		if distance < best_distance:
			best_distance = distance
			best = direction
	return best
