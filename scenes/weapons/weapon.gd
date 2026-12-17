class_name Weapon
extends Node2D
## Base of every automatic weapon: attacks on its own every `cooldown` seconds
## of its current level. Each weapon scene has a script that extends this one
## and implements _attack(). Weapons are children of the player.

## Debug: weapons that wait for an enemy on screen (area weapons) attack
## anyway, at a random point on screen. Survives restarts.
static var debug_fire_without_enemies: bool = false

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


## Direction of the next attack, from the player's position:
## 1. holding the mouse button: toward the mouse;
## 2. auto aim on: toward the closest enemy within target_range();
## 3. otherwise: where the player is looking.
func attack_direction() -> Vector2:
	var origin: Vector2 = player.global_position
	var aimed: bool = is_signature()
	if aimed and Input.is_action_pressed(&"aim_with_mouse"):
		var to_mouse: Vector2 = player.get_global_mouse_position() - origin
		if not to_mouse.is_zero_approx():
			return to_mouse.normalized()
	if player.auto_aim or not aimed:
		var nearest: int = enemies.query_nearest(origin, target_range())
		if nearest != -1:
			var to_enemy: Vector2 = enemies.position_of(nearest) - origin
			if not to_enemy.is_zero_approx():
				return to_enemy.normalized()
	return player.facing_direction


## How far this weapon picks targets: the smaller of the character's auto aim
## range and the weapon's reach at its current level, so a weapon never aims
## at an enemy it cannot reach ("Mira das armas" in the GDD).
func target_range() -> float:
	return minf(player.data.auto_aim_range, stats().reach)


## Whether this is the character's signature weapon (the one they start
## with). Only the signature attack is aimed by the player; see
## attack_direction().
func is_signature() -> bool:
	return player.data.starting_weapon == data


func stats() -> WeaponLevel:
	return data.level_stats(level)


## Final damage of one hit: the level's damage times the player's multiplier.
func damage_of(current: WeaponLevel) -> float:
	return current.damage * player.damage_multiplier()


func can_level_up() -> bool:
	return level < data.max_level()


func level_up() -> void:
	if not can_level_up():
		return
	level += 1
	Events.weapon_changed.emit(data.name_key, level)


func _physics_process(delta: float) -> void:
	if enemies == null or not player.can_attack():
		return
	_cooldown_left -= delta
	if _cooldown_left > 0.0 or not _has_target():
		return
	var current: WeaponLevel = stats()
	_cooldown_left = current.cooldown * player.cooldown_multiplier()
	_attack(current)


## Whether the weapon can attack now. A weapon that needs a target it can't
## find (e.g. an enemy on screen) returns false and waits, without spending
## its cooldown; it is asked again on the next physics step.
func _has_target() -> bool:
	return true


## Performs one attack with the given stats. Implemented by each weapon.
func _attack(_stats: WeaponLevel) -> void:
	pass
