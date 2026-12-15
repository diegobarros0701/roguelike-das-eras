class_name GameSpeed
extends RefCounted
## Single place that controls how fast the game runs. Every effect asks for
## what it wants under its own name and releases it when done; the game
## applies the combination of the requests still active, so when one ends the
## speed goes back to what the others ask for, never straight to 100%.
##
## Two kinds of request:
## - speed (slow motion, hit stop): Engine.time_scale = the lowest speed asked;
## - pause (level up, death screen): the scene tree is paused while any pause is
##   active. Screens marked "Always" keep working; the game stops.
##
## Static like GameSettings: call reset() when a run starts.
##
## Debug (testing animations): `debug_scale` multiplies everything, the
## requests above and the parts of the game that count real time (the era
## transition, the HUD title, hit stops). It survives restarts.

## Debug speeds the +/- keys step through.
const DEBUG_STEPS: Array[float] = [0.1, 0.25, 0.5, 1.0, 2.0]

static var _speeds: Dictionary[StringName, float] = {}
static var _pauses: Dictionary[StringName, bool] = {}
## Bumped on every freeze() of a name, so an older timer doesn't end a newer one.
static var _freeze_generation: Dictionary[StringName, int] = {}
static var _debug_scale: float = 1.0


## Clears every request (new run or restart).
static func reset() -> void:
	_speeds.clear()
	_pauses.clear()
	_freeze_generation.clear()
	_apply()


## Asks the game to run at `scale` (0 = frozen, 0.3 = slow motion, 1 = normal).
static func request(id: StringName, scale: float) -> void:
	_speeds[id] = maxf(scale, 0.0)
	_apply()


static func release(id: StringName) -> void:
	_speeds.erase(id)
	_apply()


## Freezes the game for `duration` real seconds under the name `id`.
static func freeze(id: StringName, duration: float) -> void:
	var generation: int = _freeze_generation.get(id, 0) + 1
	_freeze_generation[id] = generation
	request(id, 0.0)
	var tree: SceneTree = _tree()
	if tree == null:
		return
	# Process always, ignore time scale: it must end even while frozen.
	var timer: SceneTreeTimer = tree.create_timer(duration / _debug_scale, true, false, true)
	timer.timeout.connect(func() -> void:
		if _freeze_generation.get(id, 0) == generation:
			release(id))


static func pause(id: StringName) -> void:
	_pauses[id] = true
	_apply()


static func unpause(id: StringName) -> void:
	_pauses.erase(id)
	_apply()


static func is_paused() -> bool:
	return not _pauses.is_empty()


static func is_paused_by(id: StringName) -> bool:
	return _pauses.has(id)


## Current speed from the speed requests (1 when there are none).
static func speed() -> float:
	var lowest: float = 1.0
	for id: StringName in _speeds:
		lowest = minf(lowest, _speeds[id])
	return lowest


## Debug speed multiplier (1 = normal).
static func debug_scale() -> float:
	return _debug_scale


## Debug: next (`direction` 1) or previous (-1) speed in DEBUG_STEPS.
static func step_debug_scale(direction: int) -> void:
	var index: int = DEBUG_STEPS.find(_debug_scale)
	if index < 0:
		index = DEBUG_STEPS.find(1.0)
	_debug_scale = DEBUG_STEPS[clampi(index + direction, 0, DEBUG_STEPS.size() - 1)]
	_apply()


## Scales a real-time delta by the debug speed. Use it wherever the game
## counts real time instead of game time.
static func real_delta(seconds: float) -> float:
	return seconds * _debug_scale


static func _apply() -> void:
	Engine.time_scale = speed() * _debug_scale
	var tree: SceneTree = _tree()
	if tree != null:
		tree.paused = is_paused()


static func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
