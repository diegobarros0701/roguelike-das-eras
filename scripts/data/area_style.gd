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
@export var ring_dash: int = 4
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
@export var column_width_by_level: PackedInt32Array = PackedInt32Array([6, 6, 8, 8, 9, 11])
@export var column_edge_color: Color = Color(0.25, 0.9, 1.0)
@export var column_core_color: Color = Color(1.0, 1.0, 1.0)
## Fraction of the width that is the white core.
@export var column_core_fraction: float = 0.4
## Lit area on the ground while the attack is on.
@export var lit_fill_color: Color = Color(0.7, 0.95, 1.0, 0.3)

@export_group("Variation torch")
## Variation "torch": the whole attack is a blowtorch made of energy (only
## the Technology colors: cyan, magenta and white, never glowing metal). A
## thin beam comes down and, near the ground, thickens and opens into a cone
## of flame whose width and brightness flicker; a short flame sprays sideways
## where it touches and many sparks fly out in a fan, bounce and go out in
## steps. The ground glows in rings of pixels (white, cyan, magenta) that grow
## to the edge of the damage zone. Going out, the beam is cut from the top
## down and the mark cools in steps: the white goes, the cyan shrinks, the
## magenta darkens.
@export var torch_width_by_level: PackedInt32Array = PackedInt32Array([4, 4, 4, 5, 5, 6])
## Seconds between new shapes of the flickering parts (beam, cone, flame).
@export var flicker_interval: float = 0.05
## Cone of flame at the bottom of the beam: its height (px), its width at the
## ground by level (px), how much the width flickers (px) and the range of
## the white core's share of it (it flickers between both: the brightness).
@export var cone_height: int = 18
@export var cone_width_by_level: PackedInt32Array = PackedInt32Array([11, 11, 13, 14, 15, 19])
@export var cone_flicker: int = 2
@export var cone_core_fraction: Vector2 = Vector2(0.3, 0.6)
## Colors of the beam and the cone: edge, middle and core. The edge turns to
## `bright_edge_color` on bright flickers.
@export var torch_edge_color: Color = Color(0.95, 0.3, 0.85)
@export var torch_middle_color: Color = Color(0.25, 0.9, 1.0)
@export var torch_core_color: Color = Color(1.0, 1.0, 1.0)
@export var bright_edge_color: Color = Color(0.6, 0.95, 1.0)
## Flame spraying sideways at the contact point: length (px, min and max),
## rows and colors from the center out.
@export var flame_length: Vector2i = Vector2i(6, 13)
@export var flame_height: int = 4
@export var flame_colors: PackedColorArray = PackedColorArray([Color(1.0, 1.0, 1.0), Color(0.25, 0.9, 1.0), Color(0.95, 0.3, 0.85)])
## Sparks: bursts every `spark_interval` seconds while the beam is on, each
## thrown to one side (the burst's spread opens the fan); more of them from
## `more_sparks_from_level` (bursts per emission). Their colors are in the
## burst (`spark_burst.colors`).
@export var spark_burst: ParticleBurst
@export var spark_interval: float = 0.025
@export var more_sparks_from_level: int = 6
@export var more_sparks_factor: int = 2
## Glowing pool. It lands at `pool_start_scale` of the area's radius (times
## `max_level_pool_scale` at max level) and grows until its edge reaches the
## edge of the damage zone when the beam goes out. Strong color only at its
## edge (a solid line of `pool_colors[2]`) and at the center where the beam
## touches (a solid spot of `pool_colors[0]` ringed by `pool_colors[1]`,
## `pool_center_radius` px); the inside is a dither of single pixels (the
## ground shows between them): `pool_colors[1]` in the inner half and
## `pool_colors[2]` in the outer half, at `pool_dither_density` (0..1, in
## steps of 1/16).
@export var pool_start_scale: float = 0.35
@export var max_level_pool_scale: float = 1.4
@export var pool_colors: PackedColorArray = PackedColorArray([Color(1.0, 1.0, 1.0), Color(0.25, 0.9, 1.0), Color(0.95, 0.3, 0.85)])
@export var pool_center_radius_by_level: PackedInt32Array = PackedInt32Array([5, 5, 6, 6, 8, 10])
@export var pool_dither_density: float = 0.25
## The mark after the beam, the size of the zone and drawn like the pool
## (solid edge, dithered inside at `melt_dither_density`), cools in
## `melt_time` seconds and five steps: 1. as the pool (white center, cyan,
## magenta); 2. the white goes; 3. the cyan shrinks to half; 4. only magenta,
## darker (`melt_dark_colors[0]`); 5. darker still ([1]); then it is gone.
## Single pixels, never translucent.
@export var melt_time: float = 1.5
@export var melt_dither_density: float = 0.19
@export var melt_dark_colors: PackedColorArray = PackedColorArray([Color(0.55, 0.15, 0.5), Color(0.3, 0.08, 0.28)])

@export_group("Hits")
## Sparks on enemies hit by a pulse (at most `max_sparks_per_hit` of them).
@export var hit_burst: ParticleBurst
@export var max_sparks_per_hit: int = 10
## Height of the sparks over the ground (px).
@export var hit_height: float = 12.5

@export_group("Max level")
## From this level on, a light screen shake when the attack lands.
@export var shake_from_level: int = 6
@export var shake_amount: float = 0.08


func pool_center_radius(level: int) -> int:
	if pool_center_radius_by_level.is_empty():
		return 4
	return pool_center_radius_by_level[clampi(level - 1, 0, pool_center_radius_by_level.size() - 1)]


func cone_width(level: int) -> int:
	if cone_width_by_level.is_empty():
		return 9
	return cone_width_by_level[clampi(level - 1, 0, cone_width_by_level.size() - 1)]


func torch_width(level: int) -> int:
	if torch_width_by_level.is_empty():
		return 3
	return torch_width_by_level[clampi(level - 1, 0, torch_width_by_level.size() - 1)]


func column_width(level: int) -> int:
	if column_width_by_level.is_empty():
		return 5
	return column_width_by_level[clampi(level - 1, 0, column_width_by_level.size() - 1)]
