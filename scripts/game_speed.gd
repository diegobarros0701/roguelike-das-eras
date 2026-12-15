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

static var _speeds: Dictionary[StringName, float] = {}
static var _pauses: Dictionary[StringName, bool] = {}
## Bumped on every freeze() of a name, so an older timer doesn't end a newer one.
static var _freeze_generation: Dictionary[StringName, int] = {}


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
	var timer: SceneTreeTimer = tree.create_timer(duration, true, false, true)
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


## Current speed from the speed requests (1 when there are none).
static func speed() -> float:
	var lowest: float = 1.0
	for id: StringName in _speeds:
		lowest = minf(lowest, _speeds[id])
	return lowest


static func _apply() -> void:
	Engine.time_scale = speed()
	var tree: SceneTree = _tree()
	if tree != null:
		tree.paused = is_paused()


static func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
