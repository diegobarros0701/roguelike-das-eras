class_name LevelingData
extends Resource
## Rules of character progression inside a run: XP per level, how many choices
## each level up offers, and how many weapons and passives fit.

## XP needed to go from level 1 to level 2.
@export var xp_base: int = 5
## Extra XP needed for each following level.
@export var xp_growth: int = 6
## Options offered on each level up.
@export var choices: int = 3
## Weapon slots.
@export var weapon_slots: int = 4
## Passive slots.
@export var passive_slots: int = 3
## Most XP gems lying on the ground at once. Past it, a dying enemy's XP goes
## into the gem farthest from the player instead of a new gem (no XP is lost).
@export var gem_limit: int = 400


## XP needed to go from `level` to the next one.
func xp_required(level: int) -> int:
	return xp_base + xp_growth * maxi(level - 1, 0)
