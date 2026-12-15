class_name GameSettings
extends RefCounted
## Player options, saved in user://settings.cfg. Static: read from anywhere
## with GameSettings.screen_shake etc. There is no options menu yet; debug
## keys change them (see main.gd).

const PATH: String = "user://settings.cfg"
## Screen shake levels, from off to strong (multiplier of every shake).
const SCREEN_SHAKE_STEPS: Array[float] = [0.0, 0.5, 1.0, 1.5]

## Multiplier of every screen shake; 0 turns it off.
static var screen_shake: float = 1.0
## Whether damage numbers appear over enemies.
static var damage_numbers: bool = false

static var _loaded: bool = false


static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	var file: ConfigFile = ConfigFile.new()
	if file.load(PATH) != OK:
		return
	var shake: float = file.get_value("video", "screen_shake", screen_shake)
	var numbers: bool = file.get_value("video", "damage_numbers", damage_numbers)
	screen_shake = clampf(shake, 0.0, 2.0)
	damage_numbers = numbers


static func save_settings() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value("video", "screen_shake", screen_shake)
	file.set_value("video", "damage_numbers", damage_numbers)
	file.save(PATH)
	Events.settings_changed.emit()


## Moves to the next shake level (wrapping around to off).
static func cycle_screen_shake() -> void:
	var next: int = 0
	for k: int in SCREEN_SHAKE_STEPS.size():
		if is_equal_approx(SCREEN_SHAKE_STEPS[k], screen_shake):
			next = (k + 1) % SCREEN_SHAKE_STEPS.size()
	screen_shake = SCREEN_SHAKE_STEPS[next]
	save_settings()


static func toggle_damage_numbers() -> void:
	damage_numbers = not damage_numbers
	save_settings()
