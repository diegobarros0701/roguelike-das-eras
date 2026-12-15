class_name EraData
extends Resource
## Tunable data of one era. One .tres per era in res://data/eras/.
## The era changes the floor, the enemies that spawn and which new items the
## level up offers (items whose `era` matches `id`).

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
