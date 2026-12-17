class_name DebugOverlay
extends CanvasLayer
## Debug info in the top-left corner (game version, FPS, enemies, kills,
## player health, weapon levels, era, game speed, base resolution) and, below it, every debug
## option as a clickable button (DebugCommandList; the same commands as the
## debug keys and the debug menu). Only shown in debug builds (running from
## the editor or a debug export).

var _fps: int = -1
## Base resolution, zoom and visible size, checked each frame (DebugResolution
## changes them; the window can be resized too).
var _view_info: Vector4i = Vector4i.ZERO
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

@onready var _label: Label = $Box/Label
@onready var _commands: DebugCommandList = $Box/Commands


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


func set_commands(commands: Array[DebugCommand]) -> void:
	_commands.set_commands(commands)


func _process(_delta: float) -> void:
	var fps: int = roundi(Engine.get_frames_per_second())
	if fps != _fps:
		_fps = fps
		_dirty = true
	var window: Window = get_window()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var info: Vector4i = Vector4i(window.content_scale_size.x, DebugResolution.scale_of(window), roundi(view.x), roundi(view.y))
	if info != _view_info:
		_view_info = info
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
	if _era_name_key != &"":
		lines.append(tr("DEBUG_ERA").format({"name": tr(_era_name_key)}))
	lines.append(tr("DEBUG_GAME_SPEED").format({"speed": GameSpeed.debug_scale()}))
	var base: Vector2i = get_window().content_scale_size
	lines.append(tr("DEBUG_BASE_RESOLUTION_INFO").format({
		"width": base.x, "height": base.y, "scale": _view_info.y,
		"view_width": _view_info.z, "view_height": _view_info.w,
	}))
	_label.text = "\n".join(lines)
