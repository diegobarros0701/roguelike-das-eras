class_name DebugOverlay
extends CanvasLayer
## Debug info in the top-left corner: game version, FPS, enemies, kills, player health,
## weapon levels, god mode, spawning off and the options changed by debug keys.
## Only shown in debug builds (running from the editor or a debug export).

var _fps: int = -1
var _enemy_count: int = 0
var _health: int = 0
var _max_health: int = 0
var _god_mode: bool = false
var _kills: int = 0
var _era_name_key: StringName = &""
## Weapon or passive name key -> level, in the order they were added.
var _weapons: Dictionary[StringName, int] = {}
## The text is rebuilt at most once per frame (hundreds of kills can arrive
## in one frame).
var _dirty: bool = false

@onready var _label: Label = $Label


func _ready() -> void:
	visible = OS.is_debug_build()
	set_process(visible)
	if not visible:
		return
	Events.enemy_count_changed.connect(_on_enemy_count_changed)
	Events.player_health_changed.connect(_on_player_health_changed)
	Events.player_god_mode_changed.connect(_on_player_god_mode_changed)
	Events.enemy_killed.connect(_on_enemy_killed)
	Events.weapon_changed.connect(_on_weapon_changed)
	Events.passive_changed.connect(_on_weapon_changed)
	Events.settings_changed.connect(_refresh)
	Events.era_changed.connect(_on_era_changed)


func _process(_delta: float) -> void:
	var fps: int = roundi(Engine.get_frames_per_second())
	if fps != _fps:
		_fps = fps
		_dirty = true
	if _dirty:
		_dirty = false
		_rebuild()


func _on_enemy_count_changed(count: int) -> void:
	_enemy_count = count
	_refresh()


func _on_player_health_changed(current: int, maximum: int) -> void:
	_health = current
	_max_health = maximum
	_refresh()


func _on_player_god_mode_changed(enabled: bool) -> void:
	_god_mode = enabled
	_refresh()


func _on_enemy_killed(_at: Vector2, _data: EnemyData) -> void:
	_kills += 1
	_refresh()


func _on_weapon_changed(name_key: StringName, level: int) -> void:
	_weapons[name_key] = level
	_refresh()


func _on_era_changed(era: EraData) -> void:
	_era_name_key = era.name_key
	_refresh()


func _refresh() -> void:
	_dirty = true


func _rebuild() -> void:
	var lines: PackedStringArray = PackedStringArray([
		GameVersion.label(),
		tr("DEBUG_FPS").format({"fps": _fps}),
		tr("DEBUG_ENEMIES").format({"count": _enemy_count}),
		tr("DEBUG_KILLS").format({"count": _kills}),
		tr("DEBUG_HEALTH").format({"current": _health, "maximum": _max_health}),
	])
	for name_key: StringName in _weapons:
		lines.append(tr("DEBUG_WEAPON").format({"name": tr(name_key), "level": _weapons[name_key]}))
	if _god_mode:
		lines.append(tr("DEBUG_GOD_MODE"))
	if EnemySpawner.debug_disabled:
		lines.append(tr("DEBUG_SPAWNING_OFF"))
	lines.append(tr("DEBUG_DAMAGE_NUMBERS_ON" if GameSettings.damage_numbers else "DEBUG_DAMAGE_NUMBERS_OFF"))
	lines.append(tr("DEBUG_GAME_SPEED").format({"speed": GameSpeed.debug_scale()}))
	lines.append(tr("DEBUG_SCREEN_SHAKE").format({"percent": roundi(GameSettings.screen_shake * 100.0)}))
	if _era_name_key != &"":
		lines.append(tr("DEBUG_ERA").format({"name": tr(_era_name_key)}))
	_label.text = "\n".join(lines)
