class_name Codex
extends Resource
## The list of everything that exists in the game: weapons, passives, enemies
## (later also fusions and eras). Systems that need "all the X" read it from
## here: the level up offers, the wiki's item pages, future era data.
## Adding a new item = creating its .tres and adding it to data/codex.tres.

@export var weapons: Array[WeaponData] = []
@export var passives: Array[PassiveData] = []
@export var enemies: Array[EnemyData] = []


## Problems in the catalog (missing or repeated ids); empty when all is fine.
func validate() -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var seen: Dictionary[StringName, bool] = {}
	var entries: Array[Resource] = []
	entries.append_array(weapons)
	entries.append_array(passives)
	entries.append_array(enemies)
	for entry: Resource in entries:
		var entry_id: StringName = entry.get(&"id")
		if entry_id.is_empty():
			problems.append("Codex: %s has no id" % entry.resource_path)
		elif seen.has(entry_id):
			problems.append("Codex: id '%s' is used twice" % entry_id)
		seen[entry_id] = true
	return problems
