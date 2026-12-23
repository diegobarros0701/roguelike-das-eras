extends Node2D
## Root of the game scene. Loads the player options, starts the run with a
## clean GameSpeed, turns hit stops (short freezes for heavy events) into
## GameSpeed requests and, in debug builds, owns the debug commands: the same
## DebugCommand list runs from the debug keys, the buttons on the side of the
## screen (DebugOverlay) and the debug menu (Esc, DebugMenu).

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
## Debug: turns the regular enemy spawning off and on (EnemySpawner).
const DEBUG_SPAWNING_KEY: Key = KEY_F1
## Debug: slower / faster game (GameSpeed.DEBUG_STEPS); the keypad keys too.
const DEBUG_SLOWER_KEYS: Array[Key] = [KEY_MINUS, KEY_KP_SUBTRACT]
const DEBUG_FASTER_KEYS: Array[Key] = [KEY_EQUAL, KEY_KP_ADD]
## Debug: plays the special attack (animation test).
const DEBUG_SPECIAL_KEY: Key = KEY_E
## Debug: pauses and resumes the game (GameSpeed pause "debug").
const DEBUG_PAUSE_KEY: Key = KEY_P
const DEBUG_PAUSE_ID: StringName = &"debug"

## Checked for broken links and missing texts at startup (debug builds).
@export var wiki: WikiData

@onready var _player: Player = $World/Player
@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _leveling: LevelingSystem = $LevelingSystem
@onready var _eras: EraDirector = $EraDirector
@onready var _overlay: DebugOverlay = $DebugOverlay

var _debug_menu: DebugMenu


func _enter_tree() -> void:
	GameSettings.load_settings()
	GameSpeed.reset()


func _ready() -> void:
	get_window().title = tr("GAME_TITLE")
	Events.hit_stop.connect(_on_hit_stop)
	if OS.is_debug_build():
		if wiki != null:
			for problem: String in wiki.validate():
				push_error(problem)
		# Restart and pause must work while the game is paused, and this
		# scene pauses with the tree: a small node that always runs reads them.
		var keys: DebugAlwaysKeys = DebugAlwaysKeys.new()
		keys.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(keys)
		_debug_menu = DebugMenu.new()
		add_child(_debug_menu)
		keys.menu = _debug_menu
		var commands: Array[DebugCommand] = _debug_commands()
		_overlay.set_commands(commands)
		_debug_menu.set_commands(commands)


## Every debug option, in the order shown on screen. Button texts show the
## key and the current state.
func _debug_commands() -> Array[DebugCommand]:
	return [
		DebugCommand.new(func() -> String: return tr("DEBUG_SPAWNING_OFF" if EnemySpawner.debug_disabled else "DEBUG_SPAWNING_ON"),
				_debug_toggle_spawning),
		DebugCommand.new(func() -> String: return tr("DEBUG_SPAWN_HORDE").format({"count": DEBUG_HORDE_SIZE}),
				func() -> void: _spawner.spawn_burst(DEBUG_HORDE_SIZE)),
		DebugCommand.new(func() -> String: return tr("DEBUG_GOD_MODE_ON" if _player.god_mode else "DEBUG_GOD_MODE_OFF"),
				func() -> void: _player.god_mode = not _player.god_mode),
		DebugCommand.new(func() -> String: return tr("DEBUG_LEVEL_UP_WEAPONS"), _player.debug_level_up_weapons),
		DebugCommand.new(func() -> String: return tr("DEBUG_GAIN_LEVEL"), _leveling.debug_gain_level),
		DebugCommand.new(func() -> String: return tr("DEBUG_FIRE_WITHOUT_ENEMIES_ON" if Weapon.debug_fire_without_enemies else "DEBUG_FIRE_WITHOUT_ENEMIES_OFF"),
				func() -> void: Weapon.debug_fire_without_enemies = not Weapon.debug_fire_without_enemies),
		DebugCommand.new(func() -> String: return tr("DEBUG_DAMAGE_NUMBERS_ON" if GameSettings.damage_numbers else "DEBUG_DAMAGE_NUMBERS_OFF"),
				GameSettings.toggle_damage_numbers),
		DebugCommand.new(func() -> String: return tr("DEBUG_SCREEN_SHAKE").format({"percent": roundi(GameSettings.screen_shake * 100.0)}),
				GameSettings.cycle_screen_shake),
		DebugCommand.new(func() -> String: return tr("DEBUG_BASE_RESOLUTION").format(_base_size_args()),
				func() -> void: DebugResolution.cycle(get_window())),
		DebugCommand.new(func() -> String: return tr("DEBUG_SPECIAL_ATTACK"), _player.debug_play_special),
		DebugCommand.new(func() -> String: return tr("DEBUG_NEXT_ERA"), _eras.advance),
		DebugCommand.new(func() -> String: return tr("DEBUG_OPEN_PORTAL"), _eras.open_portal),
		DebugCommand.new(func() -> String: return tr("DEBUG_SLOWER").format({"speed": GameSpeed.debug_scale()}),
				DebugAlwaysKeys.step_speed.bind(-1)),
		DebugCommand.new(func() -> String: return tr("DEBUG_FASTER").format({"speed": GameSpeed.debug_scale()}),
				DebugAlwaysKeys.step_speed.bind(1)),
		DebugCommand.new(func() -> String: return tr("DEBUG_RESUME" if GameSpeed.is_paused_by(DEBUG_PAUSE_ID) else "DEBUG_PAUSE"),
				DebugAlwaysKeys.toggle_pause),
		DebugCommand.new(func() -> String: return tr("DEBUG_RESTART"), DebugAlwaysKeys.restart.bind(get_tree())),
	]


func _base_size_args() -> Dictionary[String, int]:
	var base: Vector2i = get_window().content_scale_size
	return {"width": base.x, "height": base.y}


func _debug_toggle_spawning() -> void:
	EnemySpawner.debug_disabled = not EnemySpawner.debug_disabled
	Events.settings_changed.emit()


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
		elif key == DEBUG_SPAWNING_KEY:
			_debug_toggle_spawning()
		elif key == DEBUG_SPECIAL_KEY:
			_player.debug_play_special()


## Freezes the game for `duration` real seconds, then goes back to whatever
## speed the other requests ask for (see GameSpeed).
func _on_hit_stop(duration: float) -> void:
	GameSpeed.freeze(&"hit_stop", duration)


## Debug keys that work even while the game is paused: R restarts the run,
## P pauses and resumes, Esc opens and closes the debug menu, - and + change
## the speed (the special attack test plays with the game paused).
class DebugAlwaysKeys extends Node:
	var menu: DebugMenu

	static func toggle_pause() -> void:
		if GameSpeed.is_paused_by(DEBUG_PAUSE_ID):
			GameSpeed.unpause(DEBUG_PAUSE_ID)
		else:
			GameSpeed.pause(DEBUG_PAUSE_ID)

	static func step_speed(direction: int) -> void:
		GameSpeed.step_debug_scale(direction)
		Events.settings_changed.emit()

	static func restart(tree: SceneTree) -> void:
		tree.reload_current_scene()

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed(&"restart"):
			get_viewport().set_input_as_handled()
			restart(get_tree())
		elif event.is_action_pressed(&"ui_cancel") and menu != null:
			get_viewport().set_input_as_handled()
			menu.toggle()
		elif event is InputEventKey and event.is_pressed() and not event.is_echo():
			var key: Key = (event as InputEventKey).physical_keycode
			if key == DEBUG_PAUSE_KEY:
				get_viewport().set_input_as_handled()
				toggle_pause()
			elif key in DEBUG_SLOWER_KEYS or key in DEBUG_FASTER_KEYS:
				get_viewport().set_input_as_handled()
				step_speed(-1 if key in DEBUG_SLOWER_KEYS else 1)
