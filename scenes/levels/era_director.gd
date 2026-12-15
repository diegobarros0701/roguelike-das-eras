class_name EraDirector
extends Node
## Keeps track of the current era of the run and how long the player has been
## in it. When the era changes it emits Events.era_changed; the floor, the
## enemy spawner and the level up listen to that signal, so none of them needs
## to know about the others.
##
## Leaving an era (rules in RunData.portal, the same for every era): after
## `open_after` seconds a portal to the next era opens
## near the player, with a protection zone enemies can't enter. A deadline
## starts: while it runs the era collapses (more packs, cracks and tremors near
## the screen edges); when it ends the portal pulls the player in. Touching the
## portal switches the era (a "dry" switch for now; the transition effects
## come next).

const GROUP: StringName = &"era_director"
## The player goes through the portal when this close to its feet (px).
const ENTER_DISTANCE: float = 10.0

@export var run: RunData
@export var player: Player
@export var portal_scene: PackedScene
## Parent of the portal (the y-sorted World, so the player can walk around it).
@export var world: Node2D
## Under the characters: where the protection zone is drawn.
@export var ground_layer: Node2D

## Current era (null before the run starts).
var era: EraData
## Seconds spent in the current era.
var time_in_era: float = 0.0

var _era_index: int = -1
var _portal: Portal
var _deadline_left: float = 0.0
var _crack_cooldown: float = 0.0
var _effects: PixelEffects


func _ready() -> void:
	add_to_group(GROUP)
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	# Deferred so every listener is ready when the first era is announced.
	_enter_era.call_deferred(0)


func _physics_process(delta: float) -> void:
	if era == null:
		return
	time_in_era += delta
	if _portal == null:
		if has_next_era() and time_in_era >= _rules().open_after:
			open_portal()
		return
	if player == null or not player.is_alive():
		return
	_update_deadline(delta)
	_update_collapse(delta)
	if player.global_position.distance_to(_portal.global_position) <= ENTER_DISTANCE:
		_go_through_portal()


## True when the run has an era after the current one.
func has_next_era() -> bool:
	return run != null and _era_index + 1 < run.eras.size()


## Opens the portal to the next era near the player (also the debug key).
func open_portal() -> void:
	if _portal != null or not has_next_era() or player == null:
		return
	var destination: EraData = run.eras[_era_index + 1]
	var angle: float = randf() * TAU
	var rules: PortalRules = _rules()
	var offset: Vector2 = Vector2(cos(angle) * rules.offset.x, sin(angle) * rules.offset.y)
	_portal = portal_scene.instantiate() as Portal
	_portal.colors = destination.portal_colors
	_portal.protection_radius = rules.protection_radius
	_portal.ground_layer = ground_layer
	_portal.position = (player.global_position + offset).round()
	world.add_child(_portal)
	_deadline_left = rules.deadline
	_crack_cooldown = 0.0
	Events.portal_opened.emit(_portal.global_position, rules.protection_radius)
	Events.portal_countdown.emit(_deadline_left)
	Events.collapse_changed.emit(rules.spawn_interval_scale)


## Moves on to the next era of the run, if there is one.
func advance() -> void:
	if has_next_era():
		_close_portal()
		_enter_era(_era_index + 1)


func _update_deadline(delta: float) -> void:
	if _deadline_left <= 0.0:
		return
	_deadline_left = maxf(_deadline_left - delta, 0.0)
	Events.portal_countdown.emit(_deadline_left)
	if _deadline_left <= 0.0:
		player.pull_toward(_portal.global_position, _rules().pull_speed)


## Cracks and tremors near the screen edges, more often as time runs out.
func _update_collapse(delta: float) -> void:
	var rules: PortalRules = _rules()
	var progress: float = 1.0 - _deadline_left / maxf(rules.deadline, 0.001)
	_crack_cooldown -= delta
	if _crack_cooldown > 0.0:
		return
	_crack_cooldown = lerpf(rules.crack_interval.x, rules.crack_interval.y, progress)
	Events.screen_shake.emit(lerpf(rules.shake.x, rules.shake.y, progress))
	if _effects != null:
		_effects.add_crack(_random_edge_point(), rules.crack_length, era.collapse_crack_color, rules.crack_lifetime)


## A random point in the outer band of the visible area around the player.
func _random_edge_point() -> Vector2:
	var half: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var along: float = randf_range(-1.0, 1.0)
	var inset: float = randf_range(0.8, 0.95)
	var point: Vector2
	match randi() % 4:
		0:
			point = Vector2(along * half.x, -half.y * inset)
		1:
			point = Vector2(along * half.x, half.y * inset)
		2:
			point = Vector2(-half.x * inset, along * half.y)
		_:
			point = Vector2(half.x * inset, along * half.y)
	return (player.global_position + point).round()


func _go_through_portal() -> void:
	player.stop_pull()
	advance()


func _close_portal() -> void:
	if _portal == null:
		return
	_portal.queue_free()
	_portal = null
	_deadline_left = 0.0
	Events.portal_closed.emit()
	Events.collapse_changed.emit(1.0)
	if player != null:
		player.stop_pull()


## Rules of the portal (defaults when the run has none, so it still works).
func _rules() -> PortalRules:
	if run == null or run.portal == null:
		return PortalRules.new()
	return run.portal


func _enter_era(index: int) -> void:
	if run == null or index < 0 or index >= run.eras.size():
		push_error("EraDirector: the run has no era %d" % index)
		return
	_era_index = index
	era = run.eras[index]
	time_in_era = 0.0
	Events.era_changed.emit(era)
