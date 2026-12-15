extends Node2D
## Root of the game scene. Loads the player options, starts the run with a
## clean GameSpeed, turns hit stops (short freezes for heavy events) into
## GameSpeed requests and handles debug keys (debug builds only).

## Enemies spawned at once by the debug horde key.
const DEBUG_HORDE_SIZE: int = 500
## Debug keys for player options, until there is an options menu. Physical
## keys, read directly (not input actions) since they are temporary.
const DEBUG_DAMAGE_NUMBERS_KEY: Key = KEY_F7
## Not F8: when the game runs from the editor, F8 stops it.
const DEBUG_SCREEN_SHAKE_KEY: Key = KEY_F11
## Debug: jumps to the next era of the run at once (no portal, no effects).
const DEBUG_NEXT_ERA_KEY: Key = KEY_F9
## Debug: opens the portal to the next era at once.
const DEBUG_OPEN_PORTAL_KEY: Key = KEY_F10

## Checked for broken links and missing texts at startup (debug builds).
@export var wiki: WikiData

@onready var _player: Player = $World/Player
@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _leveling: LevelingSystem = $LevelingSystem
@onready var _eras: EraDirector = $EraDirector


func _enter_tree() -> void:
	GameSettings.load_settings()
	GameSpeed.reset()


func _ready() -> void:
	get_window().title = tr("GAME_TITLE")
	Events.hit_stop.connect(_on_hit_stop)
	if OS.is_debug_build() and wiki != null:
		for problem: String in wiki.validate():
			push_error(problem)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event.is_action_pressed(&"debug_spawn_horde"):
		_spawner.spawn_burst(DEBUG_HORDE_SIZE)
	elif event.is_action_pressed(&"debug_god_mode"):
		_player.god_mode = not _player.god_mode
	elif event.is_action_pressed(&"debug_level_up"):
		_player.debug_level_up_weapons()
	elif event.is_action_pressed(&"debug_gain_level"):
		_leveling.debug_gain_level()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		var key: Key = (event as InputEventKey).physical_keycode
		if key == DEBUG_DAMAGE_NUMBERS_KEY:
			GameSettings.toggle_damage_numbers()
		elif key == DEBUG_SCREEN_SHAKE_KEY:
			GameSettings.cycle_screen_shake()
		elif key == DEBUG_NEXT_ERA_KEY:
			_eras.advance()
		elif key == DEBUG_OPEN_PORTAL_KEY:
			_eras.open_portal()


## Freezes the game for `duration` real seconds, then goes back to whatever
## speed the other requests ask for (see GameSpeed).
func _on_hit_stop(duration: float) -> void:
	GameSpeed.freeze(&"hit_stop", duration)
