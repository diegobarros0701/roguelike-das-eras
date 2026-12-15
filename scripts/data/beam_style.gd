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
@export var emitter_side: float = 34.0
## Height of the emitter (and of the beam) above the ground: the height of the
## enemies' bodies, so the beam goes through them.
@export var emitter_height: float = 12.0
## The emitter is a diamond of pixels: pixels from its center to a tip.
@export var emitter_radius_by_level: PackedInt32Array = PackedInt32Array([4, 4, 4, 5, 5, 5])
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
@export var aim_dash: int = 3
@export var aim_gap: int = 3
## Pixels per second the dashes move toward the tip.
@export var aim_dash_speed: float = 60.0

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
@export var max_level_flash_size: int = 5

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


func emitter_radius(level: int) -> int:
	if emitter_radius_by_level.is_empty():
		return 4
	return emitter_radius_by_level[clampi(level - 1, 0, emitter_radius_by_level.size() - 1)]
