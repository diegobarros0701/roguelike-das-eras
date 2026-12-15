class_name AreaStyle
extends Resource
## Look of an area attack (AreaWeapon), e.g. the Orbital strike. Only visuals
## and the timing of the warning and the fade: the damage, the area and how
## long the attack stays on are in the weapon's levels (WeaponData). Each
## variation of the attack adds its own group below.

@export_group("Sequence")
## Seconds of warning on the ground before the attack lands.
@export var warn_time: float = 0.5
## Seconds the attack takes to go out after it ends.
@export var off_time: float = 0.2

@export_group("Warning")
## The area on the ground (a 2:1 ellipse): fill and edge.
@export var area_fill_color: Color = Color(0.25, 0.9, 1.0, 0.18)
@export var area_edge_color: Color = Color(0.25, 0.9, 1.0, 0.8)
## Dashed ring that closes in to the size of the area during the warning:
## how much bigger it starts (1 = twice the area), its dashes and color.
@export var ring_start_scale: float = 1.0
@export var ring_dash: int = 3
@export var ring_gap: int = 2
@export var ring_color: Color = Color(0.95, 0.3, 0.85)
## Thin line of light from the top of the screen to the center, lit during
## the warning (grows down from the top), and its flicker.
@export var sky_line_color: Color = Color(0.7, 0.95, 1.0, 0.8)
@export var sky_line_flicker: float = 0.05
## Opacity steps of the fades (never smooth).
@export var fade_steps: int = 3

@export_group("Strike")
## Column of light from the top of the screen to the ground: width by level
## (px), its layers and how the column thins in steps when it goes out.
@export var column_width_by_level: PackedInt32Array = PackedInt32Array([5, 5, 6, 6, 7, 9])
@export var column_edge_color: Color = Color(0.25, 0.9, 1.0)
@export var column_core_color: Color = Color(1.0, 1.0, 1.0)
## Fraction of the width that is the white core.
@export var column_core_fraction: float = 0.4
## Lit area on the ground while the attack is on.
@export var lit_fill_color: Color = Color(0.7, 0.95, 1.0, 0.3)

@export_group("Variation torch")
## Variation "torch": the whole attack is a blowtorch. A thin, concentrated
## beam (width by level, flickering by a pixel) stays on the point; where it
## touches, a short flame sprays sideways and sparks fly out in a fan, bounce
## and go out in steps; the ground under it glows (white center, cyan and
## magenta edges) and grows a little while it is on. Going out, the beam is
## cut from the top down and the molten mark cools down and vanishes.
@export var torch_width_by_level: PackedInt32Array = PackedInt32Array([3, 3, 3, 4, 4, 5])
## Seconds between redraws of the flickering parts (beam, flame).
@export var flicker_interval: float = 0.05
## Flame at the contact point: length sideways (px, min and max) and its
## colors from the center out.
@export var flame_length: Vector2i = Vector2i(5, 10)
@export var flame_height: int = 3
@export var flame_colors: PackedColorArray = PackedColorArray([Color(1.0, 1.0, 1.0), Color(0.25, 0.9, 1.0), Color(0.95, 0.3, 0.85)])
## Sparks: a burst every `spark_interval` seconds while the beam is on, more
## of them from `more_sparks_from_level` (bursts per emission).
@export var spark_burst: ParticleBurst
@export var spark_interval: float = 0.06
@export var more_sparks_from_level: int = 6
@export var more_sparks_factor: int = 2
## Glowing ground: the last color (magenta) fills the whole damage zone; the
## others (white center, cyan around it) are a pool whose size (fractions of
## the area's radius) grows from when the beam lands to when it goes out; at
## max level it is wider by `max_level_pool_scale`.
@export var pool_scale: Vector2 = Vector2(0.35, 0.6)
@export var max_level_pool_scale: float = 1.4
@export var pool_colors: PackedColorArray = PackedColorArray([Color(1.0, 1.0, 1.0, 0.9), Color(0.25, 0.9, 1.0, 0.7), Color(0.95, 0.3, 0.85, 0.5)])
## The molten mark after the beam: seconds it stays and the colors it cools
## through, one step each.
@export var melt_time: float = 1.5
@export var melt_colors: PackedColorArray = PackedColorArray([Color(0.6, 0.95, 1.0, 0.6), Color(0.25, 0.9, 1.0, 0.45), Color(0.95, 0.3, 0.85, 0.4), Color(0.35, 0.12, 0.3, 0.3), Color(0.1, 0.06, 0.12, 0.2)])

@export_group("Hits")
## Sparks on enemies hit by a pulse (at most `max_sparks_per_hit` of them).
@export var hit_burst: ParticleBurst
@export var max_sparks_per_hit: int = 10
## Height of the sparks over the ground (px).
@export var hit_height: float = 10.0

@export_group("Max level")
## From this level on, a light screen shake when the attack lands.
@export var shake_from_level: int = 6
@export var shake_amount: float = 0.08


func torch_width(level: int) -> int:
	if torch_width_by_level.is_empty():
		return 3
	return torch_width_by_level[clampi(level - 1, 0, torch_width_by_level.size() - 1)]


func column_width(level: int) -> int:
	if column_width_by_level.is_empty():
		return 5
	return column_width_by_level[clampi(level - 1, 0, column_width_by_level.size() - 1)]
