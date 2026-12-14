class_name WeaponData
extends Resource
## Tunable data of one weapon. One .tres per weapon in res://data/weapons/.

## Translation key of the weapon's name (see localization/translations.csv).
@export var name_key: StringName = &""
## Translation key of the weapon's description (shown on level up cards).
@export var description_key: StringName = &""
## Era the weapon belongs to (e.g. "stone", "technology").
@export var era: StringName = &""
## Scene with the weapon's behavior (a script that extends Weapon).
@export var scene: PackedScene
## Stats per level: the first entry is level 1. The weapon's max level is the size.
@export var levels: Array[WeaponLevel] = []


func max_level() -> int:
	return levels.size()


## Stats at a level (1-based), clamped to the levels that exist.
func level_stats(level: int) -> WeaponLevel:
	return levels[clampi(level, 1, levels.size()) - 1]
