class_name EraData
extends Resource
## Tunable data of one era. One .tres per era in res://data/eras/.
## The era changes the floor, the enemies that spawn and which new items the
## level up offers (items whose `era` matches `id`). How the player leaves an
## era is the same for every era (PortalRules, in RunData); only the look of
## it depends on the era: the cracks of the era that collapses and the colors
## of the portal that leads here.

## Stable id, used by weapons and passives to say which era they belong to
## (e.g. "stone"). Never change it after release.
@export var id: StringName = &""
## Translation key of the era's name (see localization/translations.csv).
@export var name_key: StringName = &""

@export_group("Floor")
## The two tones of the checkerboard floor.
@export var ground_color_a: Color = Color("4a5a3a")
@export var ground_color_b: Color = Color("52633f")
## Thin line on the edges of the floor tiles (alpha 0 = no lines).
@export var ground_line_color: Color = Color(0.0, 0.0, 0.0, 0.0)

@export_group("Enemies")
## How the era's enemies spawn.
@export var wave: WaveData

@export_group("HUD")
## Accent color of the HUD in this era (XP bar, era title).
@export var hud_accent: Color = Color(0.37, 0.78, 0.95)

@export_group("Temporal wave look")
## This era's material in the temporal wave: when leaving it, these particles
## fly off the wave front (e.g. stone dust); when arriving, they mix in too
## (e.g. neon sparks) and burst from the enemies the wave dissolves.
@export var wave_particles: ParticleBurst

@export_group("Collapse look")
## Color of the cracks while this era collapses (the portal is open).
@export var collapse_crack_color: Color = Color(0.16, 0.11, 0.07, 0.9)

@export_group("Portal look")
## Colors of a portal that leads to this era (the ring alternates between them).
@export var portal_colors: PackedColorArray = PackedColorArray([Color.WHITE])
