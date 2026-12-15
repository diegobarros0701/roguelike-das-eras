class_name PassiveData
extends Resource
## Tunable data of one passive. One .tres per passive in res://data/passives/.

## Attribute a passive improves.
enum Stat {
	MAX_HEALTH, ## Flat extra health points.
	DAMAGE, ## Percent extra damage for every weapon.
	MOVE_SPEED, ## Percent extra movement speed.
	COOLDOWN, ## Percent shorter cooldown for every weapon.
}

## Era value for passives offered in any era.
const UNIVERSAL: StringName = &"universal"

## Stable id, used for links in the wiki and saved data. Never change it
## after release (the file name and the name key may change).
@export var id: StringName = &""
## Translation key of the passive's name.
@export var name_key: StringName = &""
## Translation key of the description; "{value}" is replaced by the bonus.
@export var description_key: StringName = &""
## Translation key of the wiki's flavor text (optional, in localization/wiki.csv).
@export var lore_key: StringName = &""
## Era the passive belongs to (e.g. "stone"), or "universal".
@export var era: StringName = &""
@export var stat: Stat = Stat.MAX_HEALTH
## Total bonus at each level: the first entry is level 1. The max level is the size.
@export var values: Array[float] = []


func max_level() -> int:
	return values.size()


## Total bonus at a level (0 when the passive isn't owned).
func value_at(level: int) -> float:
	if level <= 0 or values.is_empty():
		return 0.0
	return values[clampi(level, 1, values.size()) - 1]
