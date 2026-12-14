class_name UpgradeOption
extends RefCounted
## One choice offered on level up: a weapon or a passive, new or a level up.

var weapon: WeaponData
var passive: PassiveData
## Level the item will have after choosing this option (1 = new).
var next_level: int = 1


static func for_weapon(weapon_data: WeaponData, level: int) -> UpgradeOption:
	var option: UpgradeOption = UpgradeOption.new()
	option.weapon = weapon_data
	option.next_level = level
	return option


static func for_passive(passive_data: PassiveData, level: int) -> UpgradeOption:
	var option: UpgradeOption = UpgradeOption.new()
	option.passive = passive_data
	option.next_level = level
	return option


func title() -> String:
	return tr(weapon.name_key if weapon != null else passive.name_key)


## "New!" for an item the player doesn't have yet, otherwise its next level.
func level_text() -> String:
	if next_level <= 1:
		return tr(&"UI_CARD_NEW")
	return tr(&"UI_CARD_LEVEL").format({"level": next_level})


func description() -> String:
	if weapon != null:
		return tr(weapon.description_key)
	return tr(passive.description_key).format({"value": roundi(passive.value_at(next_level))})


func apply(player: Player) -> void:
	if weapon != null:
		player.gain_weapon(weapon)
	else:
		player.gain_passive(passive)
