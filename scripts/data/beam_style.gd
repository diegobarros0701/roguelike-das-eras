class_name BeamStyle
extends Resource
## Look of a beam weapon (the Laser): the conjured emitter, the beam, its hits
## and max-level extras. Only visuals and the timing of the shot's sequence;
## damage, reach, width, firing time and the time between pulses are in the
## weapon's levels (WeaponLevel).
##
## Sizes are in game pixels. Arrays "by level" have one entry per weapon
## level; the last entry is used for higher levels.

@export_group("Sequence")
## A shot: the emitter appears, charges (the aim is locked when the charge
## starts), fires for the level's `duration` and turns off. The cooldown
## counts after the whole sequence.
@export var appear_time: float = 0.15
@export var charge_time: float = 0.15
@export var off_time: float = 0.15

@export_group("Emitter")
## The emitter is conjured beside the player (an "echo of time", never in her
## hand) and follows her while she moves.
## Horizontal distance from the player to the emitter, on the side of the shot.
@export var emitter_side: float = 42.5
## Height of the emitter (and of the beam) above the ground: the height of the
## enemies' bodies, so the beam goes through them.
@export var emitter_height: float = 15.0
## The emitter is a diamond of pixels: pixels from its center to a tip.
@export var emitter_radius_by_level: PackedInt32Array = PackedInt32Array([5, 5, 5, 6, 6, 6])
@export var emitter_border_color: Color = Color(0.25, 0.9, 1.0)
@export var emitter_core_color: Color = Color(0.95, 0.3, 0.85)
## During the charge the core lights up in steps, up to this color.
@export var emitter_charged_color: Color = Color(1.0, 1.0, 1.0)
@export var charge_steps: int = 3
## It is assembled (and taken apart at the end) in horizontal lines, like a TV
## picture with interference: each line appears at its own moment, shifted
## sideways by up to `line_jitter` pixels for its first `line_jitter_time` s.
@export var line_jitter: int = 2
@export var line_jitter_time: float = 0.04
## Max level: a glow around the emitter, pulsing in steps.
@export var glow_from_level: int = 6
@export var glow_color: Color = Color(0.95, 0.3, 0.85, 0.45)
@export var glow_interval: float = 0.08

@export_group("Aim line")
## During the charge a thin dashed line shows where the beam will go.
@export var aim_line_color: Color = Color(0.25, 0.9, 1.0, 0.7)
@export var aim_dash: int = 4
@export var aim_gap: int = 4
## Pixels per second the dashes move toward the tip.
@export var aim_dash_speed: float = 75.0

@export_group("Beam")
## The width of the level counts all layers: a magenta outline of
## `outline_pixels` on both sides, cyan inside it and a white core
## (`core_fraction` of the cyan, at least 1 px).
@export var outline_color: Color = Color(0.95, 0.3, 0.85)
@export var inner_color: Color = Color(0.25, 0.9, 1.0)
@export var core_color: Color = Color(1.0, 1.0, 1.0)
@export var outline_pixels: int = 1
@export_range(0.0, 1.0) var core_fraction: float = 0.4
## Seconds the beam takes to reach its full length when it comes out.
@export var extend_time: float = 0.03
## Flash at the emitter's mouth when the beam comes out (half size in pixels
## and seconds); bigger, with a small screen shake, at max level.
@export var muzzle_flash_size: int = 2
@export var muzzle_flash_time: float = 0.05
@export var max_level_flash_size: int = 6

@export_group("Lightning")
## Variation "lightning": the beam is a zigzag between the emitter and the tip,
## with a joint about every `joint_spacing` px moved sideways by up to the
## level's deviation, drawn anew every `redraw_interval` seconds, with the
## beam's layers. On every pulse of damage a few short branches jump from the
## beam toward enemies near it (only visual: the damage stays on the line).
## Turning off, the zigzag breaks into pieces that vanish in steps.
@export var joint_spacing: float = 15.0
@export var joint_spacing_jitter: float = 2.5
@export var deviation_by_level: PackedInt32Array = PackedInt32Array([4, 4, 4, 5, 5, 8])
@export var redraw_interval: float = 0.05
@export var branch_count_by_level: PackedInt32Array = PackedInt32Array([2, 2, 3, 3, 3, 5])
## Length range of a branch (px) and how far from the beam enemies attract one.
@export var branch_length: Vector2 = Vector2(10.0, 20.0)
@export var branch_search: float = 30.0
## Seconds a branch stays, joints in it and their sideways jitter (px).
@export var branch_time: float = 0.07
@export var branch_joints: int = 2
@export var branch_jitter: float = 2.5
@export var branch_color: Color = Color(0.25, 0.9, 1.0)
@export var branch_core_color: Color = Color(1.0, 1.0, 1.0)

@export_group("Hits")
## Sparks on every enemy the beam hits (at most `max_sparks_per_hit` enemies
## per hit, so a crowded beam doesn't flood the screen).
@export var hit_burst: ParticleBurst
@export var max_sparks_per_hit: int = 10
## Sparks at the tip of the beam on every hit.
@export var tip_burst: ParticleBurst

@export_group("Max level")
## Small screen shake when the beam comes out, from this level on (0 = none).
@export var shake_from_level: int = 6
@export_range(0.0, 1.0) var shake_amount: float = 0.08


func deviation(level: int) -> int:
	return deviation_by_level[clampi(level - 1, 0, deviation_by_level.size() - 1)] if not deviation_by_level.is_empty() else 3


func branch_count(level: int) -> int:
	return branch_count_by_level[clampi(level - 1, 0, branch_count_by_level.size() - 1)] if not branch_count_by_level.is_empty() else 2


func emitter_radius(level: int) -> int:
	if emitter_radius_by_level.is_empty():
		return 4
	return emitter_radius_by_level[clampi(level - 1, 0, emitter_radius_by_level.size() - 1)]
