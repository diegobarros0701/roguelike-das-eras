class_name EnemySpawner
extends Node
## Spawns packs of enemies just outside the screen, following a WaveData.
## The wave comes from the current era (Events.era_changed); a new era starts
## its wave from the beginning.

@export var wave: WaveData
@export var manager: EnemyManager
## Spawns happen around this node (the player).
@export var target: Node2D

var _elapsed: float = 0.0
var _cooldown: float = 0.0
## Multiplies the interval between packs (lower while the era collapses).
var _interval_scale: float = 1.0
## No new packs while on (era transition and the calm after it).
var _paused: bool = false

## Debug: no new packs while on (testing animations with nothing around).
## Static, so it survives restarting the run. The debug horde key still works.
static var debug_disabled: bool = false


func _ready() -> void:
	Events.era_changed.connect(_on_era_changed)
	Events.collapse_changed.connect(func(scale: float) -> void: _interval_scale = scale)
	Events.spawning_paused.connect(func(paused: bool) -> void: _paused = paused)


func _on_era_changed(era: EraData) -> void:
	wave = era.wave
	_elapsed = 0.0
	_cooldown = 0.0


func _physics_process(delta: float) -> void:
	if wave == null or manager == null or target == null or _paused or debug_disabled:
		return
	_elapsed += delta
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	_cooldown = wave.interval_at(_elapsed) * _interval_scale
	if manager.count >= wave.max_alive:
		return
	_spawn_pack(_random_offscreen_point(), randi_range(wave.pack_size_min, wave.pack_size_max))


## Debug: spawns many enemies at once, spread all around the screen.
func spawn_burst(amount: int) -> void:
	if wave == null or manager == null or target == null:
		return
	for i: int in amount:
		manager.spawn(wave.enemy, _random_offscreen_point())


func _spawn_pack(center: Vector2, size: int) -> void:
	for i: int in size:
		var jitter: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * wave.pack_spread
		manager.spawn(wave.enemy, center + jitter)


## A random point on a circle that encloses the visible area, plus a margin.
func _random_offscreen_point() -> Vector2:
	var view_size: Vector2 = get_viewport().get_visible_rect().size
	var distance: float = view_size.length() * 0.5 + wave.spawn_margin
	return target.global_position + Vector2.from_angle(randf() * TAU) * distance
