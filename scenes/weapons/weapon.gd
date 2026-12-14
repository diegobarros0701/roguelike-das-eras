class_name Weapon
extends Node2D
## Base of every automatic weapon: attacks on its own every `cooldown` seconds
## of its current level. Each weapon scene has a script that extends this one
## and implements _attack(). Weapons are children of the player.

var data: WeaponData
var level: int = 1
var player: Player
var enemies: EnemyManager

var _cooldown_left: float = 0.0


## Called by the player before adding the weapon to the tree.
func setup(weapon_data: WeaponData, owner_player: Player) -> void:
	data = weapon_data
	player = owner_player


func _ready() -> void:
	enemies = get_tree().get_first_node_in_group(EnemyManager.GROUP)
	if enemies == null:
		push_error("Weapon %s found no EnemyManager" % data.name_key)


func stats() -> WeaponLevel:
	return data.level_stats(level)


func can_level_up() -> bool:
	return level < data.max_level()


func level_up() -> void:
	if not can_level_up():
		return
	level += 1
	Events.weapon_changed.emit(data.name_key, level)


func _physics_process(delta: float) -> void:
	if enemies == null or not player.is_alive():
		return
	_cooldown_left -= delta
	if _cooldown_left > 0.0:
		return
	var current: WeaponLevel = stats()
	_cooldown_left = current.cooldown
	_attack(current)


## Performs one attack with the given stats. Implemented by each weapon.
func _attack(_stats: WeaponLevel) -> void:
	pass
