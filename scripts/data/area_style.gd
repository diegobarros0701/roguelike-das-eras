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


func column_width(level: int) -> int:
	if column_width_by_level.is_empty():
		return 5
	return column_width_by_level[clampi(level - 1, 0, column_width_by_level.size() - 1)]
