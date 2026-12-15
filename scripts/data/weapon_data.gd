class_name WeaponData
extends Resource
## Tunable data of one weapon. One .tres per weapon in res://data/weapons/.

## Stable id, used for links in the wiki and saved data. Never change it
## after release (the file name and the name key may change).
@export var id: StringName = &""
## Translation key of the weapon's name (see localization/translations.csv).
@export var name_key: StringName = &""
## Translation key of the weapon's description (shown on level up cards).
@export var description_key: StringName = &""
## Translation key of the wiki's flavor text (optional, in localization/wiki.csv).
@export var lore_key: StringName = &""
## Era the weapon belongs to (e.g. "stone", "technology").
@export var era: StringName = &""
## How far a hit pushes an enemy back (px), before the enemy's
## knockback_resistance. A small push that fades quickly.
@export var knockback: float = 0.0
## Scene with the weapon's behavior (a script that extends Weapon).
@export var scene: PackedScene
## Stats per level: the first entry is level 1. The weapon's max level is the size.
@export var levels: Array[WeaponLevel] = []


func max_level() -> int:
	return levels.size()


## Stats at a level (1-based), clamped to the levels that exist.
func level_stats(level: int) -> WeaponLevel:
	return levels[clampi(level, 1, levels.size()) - 1]
