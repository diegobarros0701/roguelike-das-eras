class_name LevelingSystem
extends Node
## Character level inside the run: counts XP, and on each level up pauses the
## game and offers a choice of upgrades on the LevelUpScreen.
##
## Offers: new items only from the current era (or universal passives);
## items the player already owns can always be leveled up. Full slots and
## maxed items are never offered.

## Name of this system's pause request in GameSpeed.
const PAUSE_ID: StringName = &"level_up"

@export var rules: LevelingData
@export var player: Player
@export var screen: LevelUpScreen
## Era whose new items are offered (from Events.era_changed).
var current_era: StringName = &""
## Catalog of every weapon and passive that can be offered.
@export var codex: Codex

var level: int = 1
var xp: int = 0

## Level ups earned but not chosen yet (several can come from one big pickup).
var _pending: int = 0


func _ready() -> void:
	Events.xp_collected.connect(_on_xp_collected)
	Events.era_changed.connect(func(era: EraData) -> void: current_era = era.id)
	screen.option_chosen.connect(_on_option_chosen)
	_emit_experience.call_deferred()


func required_xp() -> int:
	return rules.xp_required(level)


## Debug: gains exactly the XP missing for the next level.
func debug_gain_level() -> void:
	_on_xp_collected(required_xp() - xp)


func _on_xp_collected(amount: int) -> void:
	xp += amount
	while xp >= required_xp():
		xp -= required_xp()
		level += 1
		_pending += 1
	_emit_experience()
	if _pending > 0 and not screen.visible:
		_present_next()


func _present_next() -> void:
	var options: Array[UpgradeOption] = _roll_options()
	if options.is_empty() or not player.is_alive():
		_pending = 0
		return
	GameSpeed.pause(PAUSE_ID)
	screen.present(options)


func _on_option_chosen(option: UpgradeOption) -> void:
	option.apply(player)
	_pending -= 1
	if _pending > 0:
		_present_next()
	if _pending <= 0:
		screen.hide()
		GameSpeed.unpause(PAUSE_ID)


func _roll_options() -> Array[UpgradeOption]:
	var candidates: Array[UpgradeOption] = []
	for weapon: WeaponData in codex.weapons:
		var owned_level: int = player.weapon_level(weapon)
		if owned_level >= weapon.max_level():
			continue
		if owned_level == 0 and (weapon.era != current_era or player.weapon_count() >= rules.weapon_slots):
			continue
		candidates.append(UpgradeOption.for_weapon(weapon, owned_level + 1))
	for passive: PassiveData in codex.passives:
		var owned_level: int = player.passive_level(passive)
		if owned_level >= passive.max_level():
			continue
		var offered_here: bool = passive.era == current_era or passive.era == PassiveData.UNIVERSAL
		if owned_level == 0 and (not offered_here or player.passive_count() >= rules.passive_slots):
			continue
		candidates.append(UpgradeOption.for_passive(passive, owned_level + 1))
	candidates.shuffle()
	if candidates.size() > rules.choices:
		candidates.resize(rules.choices)
	return candidates


func _emit_experience() -> void:
	Events.experience_changed.emit(xp, required_xp(), level)
