extends Node2D
## Root of the game scene. Also handles debug keys (debug builds only).

## Enemies spawned at once by the debug horde key.
const DEBUG_HORDE_SIZE: int = 500

@onready var _player: Player = $World/Player
@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _leveling: LevelingSystem = $LevelingSystem


func _ready() -> void:
	get_window().title = tr("GAME_TITLE")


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
