class_name EraDirector
extends Node
## Keeps track of the current era of the run and how long the player has been
## in it. When the era changes it emits Events.era_changed; the floor, the
## enemy spawner and the level up listen to that signal, so none of them needs
## to know about the others.
##
## Leaving an era (rules in RunData.portal, the same for every era):
## 1. After `open_after` seconds a portal to the next era opens near the
##    player, with a protection zone enemies can't enter. A deadline starts:
##    while it runs the era collapses (more packs, cracks and tremors near the
##    screen edges).
## 2. Entry (FlickerEffect), in slow motion; the player flickers between the
##    colors of the eras. Two ways in, each with its own times:
##    - walked in (feet close enough to the portal; PortalRules "Flicker"):
##      they flicker where they stand, then a hard cut with a flash and the
##      portal closes; they come back where they stood.
##    - forced (the deadline ran out; "Tether"): a thread of energy catches
##      them; they resist (pull-resist animation) while it drags them over the
##      ground into the portal, then the cut; they come back at the portal.
## 3. Temporal wave: a ring grows from the player until it covers the screen;
##    inside it the floor is the new era's and enemies dissolve without XP.
## 4. Arrival: normal speed, the era's title and HUD color, then a calm with
##    no new enemies.
## The transition phases count real time, so the slow motion doesn't stretch
## them.

const GROUP: StringName = &"era_director"
## Name of the transition's slow motion request in GameSpeed.
const SLOW_MOTION_ID: StringName = &"era_transition"
## Longest real time counted in one frame (after a pause, a level up...).
const MAX_FRAME_TIME: float = 0.1

enum Phase { NONE, SWALLOWED, RUPTURE, WAVE, ARRIVAL, CALM }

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

var _phase: Phase = Phase.NONE
## Real seconds spent in the current phase.
var _phase_time: float = 0.0
var _last_ticks: int = 0
var _wave_center: Vector2 = Vector2.ZERO
var _wave_radius_end: float = 0.0
var _wave_emit_cooldown: float = 0.0
## The era being left, for the dust on the wave front.
var _previous_era: EraData
var _swallow_effect: FlickerEffect
## Where the player comes back (the portal, where they were reeled in).
var _flicker_spot: Vector2 = Vector2.ZERO
## Taken by force (the deadline ran out): the thread and the longer entry
## (PortalRules "Tether"). Otherwise the player walked in: the short
## flicker, no thread ("Flicker").
var _forced: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	_effects = get_tree().get_first_node_in_group(PixelEffects.GROUP)
	_last_ticks = Time.get_ticks_usec()
	# Deferred so every listener is ready when the first era is announced.
	_start_run.call_deferred()


func _physics_process(delta: float) -> void:
	if era == null or player == null:
		return
	time_in_era += delta
	if _phase != Phase.NONE and _phase != Phase.CALM:
		return
	if _portal == null:
		if _phase == Phase.NONE and has_next_era() and time_in_era >= _rules().open_after:
			open_portal()
		return
	if not player.is_alive():
		return
	if _update_deadline(delta):
		return
	_update_collapse(delta)
	if player.global_position.distance_to(_portal.global_position) <= _rules().swallow_distance:
		_swallow(false)


func _notification(what: int) -> void:
	# Time spent paused (level up, debug pause) doesn't advance the transition.
	if what == NOTIFICATION_UNPAUSED:
		_last_ticks = Time.get_ticks_usec()


## The transition runs in real time (see _real_delta), frame by frame.
func _process(_delta: float) -> void:
	var real_delta: float = _real_delta()
	if _phase == Phase.NONE:
		return
	_phase_time += real_delta
	var rules: PortalRules = _rules()
	match _phase:
		Phase.SWALLOWED:
			_update_swallow(real_delta)
			# Forced: once the thread holds the player, show where it goes.
			if _forced and _swallow_effect != null and _phase_time >= rules.tether_attach_time:
				player.camera.frame_between(_swallow_effect.position, _portal.global_position,
						rules.tether_camera_margin, rules.tether_camera_glide_rate, real_delta)
		Phase.RUPTURE:
			if _forced:
				# Reeled in; the ring closes behind the player as they arrive.
				var progress: float = clampf(_phase_time / maxf(rules.tether_zip_time, 0.001), 0.0, 1.0)
				if _swallow_effect != null:
					_swallow_effect.advance(real_delta)
					_swallow_effect.pull(progress)
					player.camera.frame_on(_swallow_effect.position, rules.tether_camera_follow_rate, real_delta)
				# Only once the player is almost there (the pull speeds up).
				_portal.closing = smoothstep(0.85, 1.0, pow(progress, rules.tether_pull_ease))
				if progress >= 1.0:
					_free_swallow_effect()
					_cut()
					_start_wave()
			else:
				# Walked in: the portal closes behind the flash.
				var progress: float = clampf(_phase_time / maxf(rules.rupture_time, 0.001), 0.0, 1.0)
				_portal.closing = progress
				if progress >= 1.0:
					_start_wave()
		Phase.WAVE:
			player.camera.settle(rules.tether_camera_follow_rate, real_delta)
			_update_wave(real_delta)
		Phase.ARRIVAL:
			player.camera.settle(rules.tether_camera_follow_rate, real_delta)
			if _phase_time >= rules.arrival_time:
				player.finish_transition()
				_set_phase(Phase.CALM)
		Phase.CALM:
			player.camera.settle(rules.tether_camera_follow_rate, real_delta)
			if _phase_time >= rules.calm_time:
				Events.spawning_paused.emit(false)
				_set_phase(Phase.NONE)


## True when the run has an era after the current one.
func has_next_era() -> bool:
	return run != null and _era_index + 1 < run.eras.size()


## True from the moment the portal swallows the player until the arrival.
func is_transitioning() -> bool:
	return _phase == Phase.SWALLOWED or _phase == Phase.RUPTURE or _phase == Phase.WAVE or _phase == Phase.ARRIVAL


## Opens the portal to the next era near the player (also the debug key).
func open_portal() -> void:
	if _portal != null or not has_next_era() or player == null or is_transitioning():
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
	Events.portal_opened.emit(_portal.global_position, rules.protection_radius, _portal.colors)
	Events.portal_countdown.emit(_deadline_left)
	Events.collapse_changed.emit(rules.spawn_interval_scale)


## Debug: switches to the next era at once, without portal or effects.
func advance() -> void:
	if not has_next_era() or is_transitioning():
		return
	_remove_portal()
	_free_swallow_effect()
	_set_phase(Phase.NONE)
	Events.spawning_paused.emit(false)
	_enter_era(_era_index + 1)
	Events.era_arrived.emit(era, true)


func _start_run() -> void:
	_enter_era(0)
	Events.era_arrived.emit(era, false)


# --- Portal open: deadline, collapse, drag ---

## Counts the deadline down; when it runs out the portal swallows the player
## from wherever they are. Returns true then.
func _update_deadline(delta: float) -> bool:
	if _deadline_left <= 0.0:
		return false
	_deadline_left = maxf(_deadline_left - delta, 0.0)
	Events.portal_countdown.emit(_deadline_left)
	if _deadline_left > 0.0:
		return false
	# Time's up: the portal takes the player by force from wherever they are.
	_swallow(true)
	return true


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


# --- Transition ---

## The portal swallows the player: slow motion, invulnerable, the player is
## taken apart into pixels that are pulled into the ring.
## `forced`: the deadline ran out (the player resists and is dragged over the
## ground); otherwise they walked in on their own.
func _swallow(forced: bool) -> void:
	var rules: PortalRules = _rules()
	_set_phase(Phase.SWALLOWED)
	_forced = forced
	_deadline_left = 0.0
	# Negative: the countdown is over (the HUD hides it).
	Events.portal_countdown.emit(-1.0)
	Events.collapse_changed.emit(1.0)
	Events.spawning_paused.emit(true)
	GameSpeed.request(SLOW_MOTION_ID, rules.slow_motion_scale)
	var texture: Texture2D = player.current_frame_texture()
	var top_left: Vector2 = player.current_frame_top_left()
	player.begin_suck()
	# Reeled into the portal, they come back there; walking in, where they
	# stood.
	_flicker_spot = _portal.global_position if forced else player.global_position
	_swallow_effect = FlickerEffect.new()
	# In the y-sorted world where the player stands.
	_swallow_effect.position = player.global_position.round()
	world.add_child(_swallow_effect)
	var ring_center: Vector2 = _portal.global_position + Vector2(0.0, -Portal.RING_HEIGHT)
	# Taken by force: turns to the portal and resists when the thread catches
	# them, dragged over the ground.
	var reaction: Player.Reaction = player.pull_resist(_portal.global_position - player.global_position) if forced else null
	_swallow_effect.start(texture, top_left, reaction, player.global_position, ring_center, _portal.global_position, forced, rules)
	_last_ticks = Time.get_ticks_usec()
	Events.sound_requested.emit(&"portal_swallow", _portal.global_position)


func _update_swallow(real_delta: float) -> void:
	var rules: PortalRules = _rules()
	if _swallow_effect != null:
		_swallow_effect.advance(real_delta)
	var progress: float = clampf(_phase_time / maxf(_swallow_time(), 0.001), 0.0, 1.0)
	_portal.pull = lerpf(1.0, 5.0, progress)
	# Then the pull (forced) or the cut (walked in).
	if progress >= 1.0:
		_start_rupture()


func _free_swallow_effect() -> void:
	if _swallow_effect != null:
		_swallow_effect.queue_free()
		_swallow_effect = null


## Seconds of flickering before the pull (forced) or the cut (walked in).
func _swallow_time() -> float:
	var rules: PortalRules = _rules()
	if _forced:
		return rules.tether_entry_time - rules.tether_zip_time
	return rules.flicker_time


## Forced: the thread reels the player in (tether_zip_time), then the cut.
## Walked in: the cut right away, and the portal closes (rupture_time).
func _start_rupture() -> void:
	_set_phase(Phase.RUPTURE)
	if _forced:
		Events.sound_requested.emit(&"tether_pull", _portal.global_position)
	else:
		_free_swallow_effect()
		_cut()


## The player is inside: hard cut and a flash.
func _cut() -> void:
	var rules: PortalRules = _rules()
	Events.screen_flash.emit(rules.flash_color, rules.flash_time)
	Events.screen_shake.emit(0.6)
	Events.sound_requested.emit(&"portal_rupture", _portal.global_position)


## The player is back where the portal was, and the temporal wave starts there.
func _start_wave() -> void:
	var rules: PortalRules = _rules()
	_wave_center = _portal.global_position
	_remove_portal()
	player.reappear(_flicker_spot)
	_set_phase(Phase.WAVE)
	_wave_emit_cooldown = 0.0
	# The wave must reach the farthest visible corner. The camera is centered
	# near the player, so half the view's diagonal plus a margin covers it.
	var view: Vector2 = get_viewport().get_visible_rect().size
	_wave_radius_end = view.length() * 0.5 + rules.wave_margin
	_previous_era = era
	# The floor needs to know the wave started before the era changes.
	Events.temporal_wave.emit(_wave_center, 0.0)
	_enter_era(_era_index + 1)
	Events.sound_requested.emit(&"temporal_wave", _wave_center)


func _update_wave(real_delta: float) -> void:
	var rules: PortalRules = _rules()
	var progress: float = clampf(_phase_time / maxf(rules.wave_time, 0.001), 0.0, 1.0)
	# Fast at first, slowing down as it reaches the edges.
	var eased: float = 1.0 - (1.0 - progress) * (1.0 - progress)
	var radius: float = _wave_radius_end * eased
	Events.temporal_wave.emit(_wave_center, radius)
	_emit_wave_front(radius, real_delta)
	if progress >= 1.0:
		Events.temporal_wave_finished.emit()
		GameSpeed.release(SLOW_MOTION_ID)
		_set_phase(Phase.ARRIVAL)
		Events.era_arrived.emit(era, true)


## Old era dust and new era sparks fly off the wave front.
func _emit_wave_front(radius: float, real_delta: float) -> void:
	var rules: PortalRules = _rules()
	_wave_emit_cooldown -= real_delta
	if _effects == null or _wave_emit_cooldown > 0.0 or radius < 4.0:
		return
	_wave_emit_cooldown = rules.wave_front_interval
	for i: int in rules.wave_front_points:
		var out: Vector2 = Vector2.from_angle(randf() * TAU)
		var at: Vector2 = (_wave_center + out * radius).round()
		var burst: ParticleBurst = era.wave_particles if i % 2 == 0 or _previous_era == null else _previous_era.wave_particles
		_effects.emit(burst, at, 5.0, 1, out)


func _remove_portal() -> void:
	if _portal == null:
		return
	_portal.queue_free()
	_portal = null
	_deadline_left = 0.0
	Events.portal_closed.emit()
	Events.collapse_changed.emit(1.0)


func _set_phase(phase: Phase) -> void:
	_phase = phase
	_phase_time = 0.0


## Real seconds since the last frame (not scaled by the slow motion).
func _real_delta() -> float:
	var now: int = Time.get_ticks_usec()
	var elapsed: float = (now - _last_ticks) / 1_000_000.0
	_last_ticks = now
	return GameSpeed.real_delta(minf(elapsed, MAX_FRAME_TIME))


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
