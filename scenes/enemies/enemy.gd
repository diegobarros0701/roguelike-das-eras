class_name Enemy
extends Node2D
## Visual of one enemy. All logic (movement, health, damage) lives in
## EnemyManager; this node only draws the animated sprite and its reactions:
## hit (white flash and a small scale pop), lunge (when it hurts the player)
## and death. Reused via a pool.
##
## Reactions are timers advanced in _process, which only runs while one is
## active: no Tween objects, so hundreds of hits per second stay cheap.
##
## Death: the enemy has already left EnemyManager's arrays (no damage, no
## hits); this node keeps drawing the death for a moment, then emits
## death_finished so the manager puts it back in the pool.

## Emitted when the death visual ends; the node can be reused.
signal death_finished(enemy: Enemy)

## Shared look of hits and lunges (set by EnemyManager).
var feedback: CombatFeedback
## Where the death burst goes (set by EnemyManager; may be null).
var effects: PixelEffects
## Position at the previous physics step (set by EnemyManager before moving
## the node), so the shadow can be interpolated like the node itself.
var ground_previous: Vector2 = Vector2.ZERO

var _data: EnemyData
var _sprite_set: PixelLabSpriteSet
var _facing: StringName = &""

var _hit_age: float = INF
var _lunge_age: float = INF
var _lunge_direction: Vector2 = Vector2.ZERO

var _dying: bool = false
var _death_age: float = 0.0
var _death_direction: Vector2 = Vector2.RIGHT
var _death_effect: DeathEffect
## Fall time: the effect's, or the PixelLab death animation's length.
var _death_fall_time: float = 0.0
var _death_animated: bool = false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	# The sprite's own offset, scale and turn are animated every frame here,
	# not in physics ticks: the parent is interpolated, the sprite isn't.
	_sprite.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	set_process(false)


## Shows this node as an enemy of the given type at a world position.
func activate(data: EnemyData, at: Vector2) -> void:
	if data != _data:
		_data = data
		_sprite_set = data.sprite_set()
		_sprite.sprite_frames = _sprite_set.frames
	# Own animation speed (EnemyData "Variety"), so a pack doesn't run in lockstep.
	_sprite.speed_scale = 1.0 + randf_range(-1.0, 1.0) * data.animation_speed_variation
	# show() must come before the reset: on a hidden node the reset is ignored,
	# and the pooled node would "fly" from where it died to where it respawns.
	show()
	position = at
	ground_previous = at
	# Don't interpolate from wherever this pooled node was before.
	reset_physics_interpolation()
	_reset_look()
	_facing = &""
	set_facing(Directions.DEFAULT)
	# Random start frame so a pack doesn't run in lockstep.
	_sprite.frame = randi() % maxi(_sprite_set.frames.get_frame_count(_sprite.animation), 1)


## Hides the node so it can go back to the pool.
func deactivate() -> void:
	hide()
	_sprite.stop()
	_reset_look()


## Short white flash and scale pop.
func hit() -> void:
	if _dying:
		return
	_hit_age = 0.0
	set_process(true)


## Quick jump toward `direction` and back, when this enemy hurts the player.
func lunge(direction: Vector2) -> void:
	if _dying:
		return
	_lunge_age = 0.0
	_lunge_direction = direction.normalized()
	set_process(true)


## Plays the death. The PixelLab death animation keeps the direction the enemy
## was facing; the fall drawn by code tips away from `direction` (the hit).
func die(direction: Vector2) -> void:
	_dying = true
	_death_age = 0.0
	# It no longer moves: the shadow stays where it fell.
	ground_previous = position
	_death_direction = direction.normalized() if not direction.is_zero_approx() else Vector2.from_angle(randf() * TAU)
	_death_effect = _data.death_effect
	_hit_age = INF
	_lunge_age = INF
	_sprite.position = Vector2.ZERO
	_sprite.modulate = Color.WHITE
	# The death keeps its own timing (its length comes from the fps).
	_sprite.speed_scale = 1.0
	_death_animated = false
	_death_fall_time = _death_effect.fall_time if _death_effect != null else 0.0
	if _data.death_animation != &"":
		# The animation keeps the direction the enemy was facing (it usually
		# faces its attacker, so the hit pushes it the other way).
		var facing: StringName = _facing if _facing != &"" else Directions.from_vector(-_death_direction)
		var anim_name: StringName = _sprite_set.resolve_nearest(_data.death_animation, facing)
		if _sprite_set.frames.has_animation(anim_name):
			_death_animated = true
			_sprite_set.frames.set_animation_loop(anim_name, false)
			_sprite.play(anim_name, _data.death_fps)
			_sprite.offset = _sprite_set.offsets.get(anim_name, Vector2.ZERO)
			_death_fall_time = _sprite_set.frames.get_frame_count(anim_name) / maxf(_data.death_fps, 1.0)
	if not _death_animated:
		_sprite.pause()
	if _death_effect != null:
		if _death_effect.screen_shake > 0.0:
			Events.screen_shake.emit(_death_effect.screen_shake)
		if _death_effect.hit_stop > 0.0:
			Events.hit_stop.emit(_death_effect.hit_stop)
	set_process(true)


## Comes apart in particles at once (temporal wave): its own death burst plus
## `extra` (the new era's particles), then hides. No death animation.
func dissolve(extra: ParticleBurst) -> void:
	if effects != null:
		var height: float = 10.0
		if _data.death_effect != null:
			height = _data.death_effect.burst_height
			effects.emit(_data.death_effect.burst, position, height, 1)
		effects.emit(extra, position, height, 1)
	deactivate()


## Where the shadow goes this frame: the node's interpolated position plus the
## sprite's own slide (lunge, death fall). `fraction` is the physics
## interpolation fraction.
func shadow_position(fraction: float) -> Vector2:
	return ground_previous.lerp(position, fraction) + _sprite.position


## Half width of this enemy's shadow before the style's scale.
func shadow_radius() -> float:
	return _data.crowd_radius if _data != null else 0.0


## Turns the sprite to a direction, keeping the current point of the run cycle.
func set_facing(direction: StringName) -> void:
	if direction == _facing or _dying:
		return
	_facing = direction
	var anim_name: StringName = _sprite_set.resolve(_data.move_animation, direction)
	var frame: int = _sprite.frame
	var progress: float = _sprite.frame_progress
	_sprite.play(anim_name, _data.move_fps)
	_sprite.offset = _sprite_set.offsets.get(anim_name, Vector2.ZERO)
	var last_frame: int = _sprite_set.frames.get_frame_count(anim_name) - 1
	_sprite.set_frame_and_progress(mini(frame, last_frame), progress)


func _process(delta: float) -> void:
	if _dying:
		_update_death(delta)
		return
	var active: bool = false
	_hit_age += delta
	_lunge_age += delta

	var color: Color = Color.WHITE
	if _hit_age < feedback.hit_flash_time:
		color = feedback.hit_flash_color
		active = true
	_sprite.modulate = color

	var pop: float = 1.0
	if _hit_age < feedback.hit_pop_time:
		pop += feedback.hit_pop_scale * sin(PI * _hit_age / feedback.hit_pop_time)
		active = true
	_sprite.scale = Vector2(pop, pop)

	var offset: Vector2 = Vector2.ZERO
	if _lunge_age < feedback.lunge_time:
		offset = _lunge_direction * feedback.lunge_distance * sin(PI * _lunge_age / feedback.lunge_time)
		active = true
	_sprite.position = offset.round()

	if not active:
		set_process(false)


func _update_death(delta: float) -> void:
	_death_age += delta
	var effect: DeathEffect = _death_effect
	if effect == null:
		_finish_death()
		return
	if not _death_animated:
		var progress: float = clampf(_death_age / maxf(_death_fall_time, 0.001), 0.0, 1.0)
		var eased: float = 1.0 - (1.0 - progress) * (1.0 - progress)
		# Tip over toward the side the hit was going (away from the attacker).
		var side: float = 1.0 if _death_direction.x >= 0.0 else -1.0
		_sprite.rotation = deg_to_rad(effect.fall_degrees) * side * eased
		_sprite.position = (_death_direction * effect.fall_slide * eased).round()
		_sprite.scale = Vector2.ONE.lerp(effect.fall_squash, eased)
	var blink_age: float = _death_age - _death_fall_time
	if blink_age >= 0.0:
		var bright: bool = int(blink_age / maxf(effect.blink_interval, 0.001)) % 2 == 0
		_sprite.modulate = effect.blink_color if bright else Color.WHITE
	if blink_age >= effect.blink_time:
		if effects != null:
			effects.emit(effect.burst, position, effect.burst_height, 1, _death_direction)
			effects.emit(effect.dust, position, 2.0, 1)
		_finish_death()


func _finish_death() -> void:
	deactivate()
	death_finished.emit(self)


func _reset_look() -> void:
	_dying = false
	_death_effect = null
	_hit_age = INF
	_lunge_age = INF
	_sprite.modulate = Color.WHITE
	_sprite.position = Vector2.ZERO
	_sprite.rotation = 0.0
	_sprite.scale = Vector2.ONE
	set_process(false)
