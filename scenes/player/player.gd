class_name Player
extends CharacterBody2D
## Playable character: moves freely in 8 directions, shows the sprite facing
## the closest available direction, takes damage and dies. Owns the weapons
## (child nodes) and the passive levels, and computes the final attributes.

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45)
## Debug: name of the special attack test's pause request in GameSpeed.
const SPECIAL_PAUSE_ID: StringName = &"special_attack"

@export var data: CharacterData
## Look of the hurt reaction (flash, blinking, shake).
@export var feedback: CombatFeedback

var health: int = 0
## Direction the player is looking: the last movement (normalized). It keeps
## its value while standing still.
var facing_direction: Vector2 = Vector2.DOWN
## Auto aim of the signature attack (the only one the player aims). On: it
## aims at the closest enemy. Off: where the player looks. Holding the mouse
## button aims it at the mouse in both cases. The other weapons always aim at
## the closest enemy (see Weapon.attack_direction).
var auto_aim: bool = true:
	set(value):
		auto_aim = value
		Events.auto_aim_changed.emit(auto_aim, _signature_name_key())
## Debug: ignores all damage.
var god_mode: bool = false:
	set(value):
		god_mode = value
		Events.player_god_mode_changed.emit(god_mode)

var _sprite_set: PixelLabSpriteSet
## Time of the walking bob (directions without a run loop).
var _bob_time: float = 0.0
## Debug: direction of the special attack being played (empty = none), and the
## sprite color to give back when it ends.
var _special_direction: StringName = &""
var _color_before_special: Color = Color.WHITE
var _facing: StringName = Directions.DEFAULT
var _current_animation: StringName = &""
var _invulnerable_time: float = 0.0
## Seconds since the last hit (drives the red flash and the blinking).
var _hurt_age: float = INF
## Level of each owned passive.
var _passive_levels: Dictionary[PassiveData, int] = {}
## During the era transition the EraDirector places and poses the player:
## no input, no damage, no attacks.
var _in_transition: bool = false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _silhouette: PlayerSilhouette = $Silhouette
@onready var _weapons: Node2D = $Weapons
## The EraDirector frames the forced pull into the portal with it.
@onready var camera: CameraShake = $Camera2D


func _ready() -> void:
	# The walking bob moves the sprite by whole pixels inside physics ticks:
	# interpolated, it would slide through half pixels.
	_sprite.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_sprite.animation_finished.connect(_end_special)
	_load_sprites()
	health = max_health()
	# Deferred so listeners that become ready after the player also get it.
	Events.player_health_changed.emit.call_deferred(health, max_health())
	set_process(false)
	Events.auto_aim_changed.emit.call_deferred(auto_aim, _signature_name_key())
	if data.starting_weapon != null:
		add_weapon(data.starting_weapon)


func _physics_process(delta: float) -> void:
	_invulnerable_time = maxf(_invulnerable_time - delta, 0.0)

	if _in_transition:
		velocity = Vector2.ZERO
		return

	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = input * move_speed()
	move_and_slide()

	if input.is_zero_approx():
		_play(data.idle_animation, data.visual.idle_fps)
	else:
		facing_direction = input.normalized()
		_facing = Directions.from_vector(input)
		_play(data.move_animation, data.visual.run_fps)
	_update_bob(delta, not input.is_zero_approx())


## Builds the animations of the character's visual and starts standing.
func _load_sprites() -> void:
	_sprite_set = PixelLabSpriteSet.from_stills(data.visual, data.idle_animation, data.move_animation,
			data.pull_resist_animation)
	_sprite.sprite_frames = _sprite_set.frames
	_play(data.idle_animation, data.visual.idle_fps)


## Debug: plays the character's special attack once, with the whole game paused and
## only the player moving (animation only: no damage, cooldown or sound).
## Ignored when the character has none, or when the game is already paused (which
## includes a special attack still playing), or without control of the player.
func debug_play_special() -> void:
	if GameSpeed.is_paused() or not can_attack():
		return
	var direction: StringName = _sprite_set.nearest_direction(CharacterVisual.SPECIAL_ANIMATION, _facing)
	if direction == &"":
		return
	_special_direction = direction
	_update_bob(0.0, false)
	# The hurt flash and blinking stop with the game: without this, the whole
	# attack would play in the color of that instant.
	_color_before_special = _sprite.modulate
	_sprite.modulate = Color.WHITE
	_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	# The silhouette copies the sprite's frame, so it has to keep running too.
	_silhouette.process_mode = Node.PROCESS_MODE_ALWAYS
	var anim_name: StringName = PixelLabSpriteSet.animation_name(CharacterVisual.SPECIAL_ANIMATION, direction)
	_sprite.play(anim_name)
	_sprite.offset = _sprite_set.offsets.get(anim_name, Vector2.ZERO)
	GameSpeed.pause(SPECIAL_PAUSE_ID)


## Back to the game, standing in the direction of the attack's last pose.
func _end_special() -> void:
	if _special_direction == &"":
		return
	_facing = _special_direction
	facing_direction = Vector2.from_angle(deg_to_rad(Directions.ANGLES_DEGREES[_special_direction]))
	_special_direction = &""
	_sprite.process_mode = Node.PROCESS_MODE_INHERIT
	_silhouette.process_mode = Node.PROCESS_MODE_INHERIT
	_sprite.modulate = _color_before_special
	_current_animation = &""
	_play(data.idle_animation, data.visual.idle_fps)
	GameSpeed.unpause(SPECIAL_PAUSE_ID)


## In the directions without a run loop only (the still sprite is a one-frame
## animation): while walking, the sprite steps up by whole pixels for the
## first half of each step and back down for the second; standing, no bob.
func _update_bob(delta: float, walking: bool) -> void:
	var has_run_loop: bool = _sprite.sprite_frames.get_frame_count(_sprite.animation) > 1
	if has_run_loop or not walking:
		_bob_time = 0.0
		_sprite.position.y = 0.0
		return
	_bob_time += delta
	var step: float = maxf(data.visual.step_time, 0.01)
	var up: bool = fmod(_bob_time, step) < step * 0.5
	_sprite.position.y = -float(data.visual.bob_height) if up else 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_auto_aim"):
		auto_aim = not auto_aim


## Whether the player's body is on screen (not swallowed by the portal).
func shows_body() -> bool:
	return visible and _sprite.visible


## The portal swallows the player: the player stops, can't be hurt and
## vanishes (a FlickerEffect takes their current frame apart and draws it
## going into the portal). The EraDirector brings them back with reappear().
func begin_suck() -> void:
	_in_transition = true
	velocity = Vector2.ZERO
	_sprite.pause()
	_sprite.visible = false
	# Weapon effects (e.g. the spear's thrust) would linger in slow motion.
	_weapons.hide()


## The frame the player is showing now (what the swallow takes apart).
func current_frame_texture() -> Texture2D:
	return _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)


## Frames of the pull-resist animation facing `direction` as closely as the
## visual allows (mirrored when that is closer), or the still pose facing it
## when the animation doesn't exist.
func pull_resist(direction: Vector2) -> Reaction:
	var wanted: float = direction.angle()
	var best: StringName = &""
	var best_mirrored: bool = false
	var best_distance: float = INF
	for candidate: StringName in Directions.ANGLES_DEGREES:
		var anim_name: StringName = PixelLabSpriteSet.animation_name(data.pull_resist_animation, candidate)
		if not _sprite_set.frames.has_animation(anim_name):
			continue
		var angle: float = deg_to_rad(Directions.ANGLES_DEGREES[candidate])
		for mirrored: bool in [false, true]:
			if mirrored and not data.pull_resist_mirror:
				continue
			# Mirrored left-right: the angle reflects around the vertical.
			var shown: float = PI - angle if mirrored else angle
			var distance: float = absf(angle_difference(wanted, shown))
			if distance < best_distance:
				best_distance = distance
				best = anim_name
				best_mirrored = mirrored
	if best == &"":
		return _still_reaction(direction)
	var reaction: Reaction = Reaction.new()
	for frame: int in _sprite_set.frames.get_frame_count(best):
		reaction.textures.append(_sprite_set.frames.get_frame_texture(best, frame))
	reaction.offset = _sprite_set.offsets.get(best, Vector2.ZERO)
	reaction.mirrored = best_mirrored
	reaction.fps = data.pull_resist_fps
	reaction.start_frame = data.pull_resist_start_frame
	reaction.loop_from = data.pull_resist_loop_from
	return reaction


## The still pose facing `direction`, never mirrored.
func _still_reaction(direction: Vector2) -> Reaction:
	var pose: StringName = _sprite_set.resolve(data.idle_animation, Directions.from_vector(direction))
	var reaction: Reaction = Reaction.new()
	reaction.textures.append(_sprite_set.frames.get_frame_texture(pose, 0))
	reaction.offset = _sprite_set.offsets.get(pose, Vector2.ZERO)
	return reaction


## Where the top-left corner of the current frame is drawn, in world space.
func current_frame_top_left() -> Vector2:
	return global_position + _sprite.position + _sprite.offset


## Back at `at`, standing, after the portal closed over the player (still in
## the transition: no control until finish_transition()).
func reappear(at: Vector2) -> void:
	global_position = at
	reset_physics_interpolation()
	_sprite.position = Vector2.ZERO
	_sprite.rotation = 0.0
	_sprite.scale = Vector2.ONE
	_sprite.visible = true
	_weapons.show()
	_play(data.idle_animation, data.visual.idle_fps)
	_sprite.play()


## Gives back control, damage and attacks at the end of the transition.
func finish_transition() -> void:
	_in_transition = false


func is_in_transition() -> bool:
	return _in_transition


## Weapons only attack while this is true.
func can_attack() -> bool:
	return is_alive() and not _in_transition


func is_alive() -> bool:
	return health > 0


# --- Attributes (base value from CharacterData plus passives) ---

func max_health() -> int:
	return data.max_health + roundi(stat_bonus(PassiveData.Stat.MAX_HEALTH))


func move_speed() -> float:
	return data.move_speed * (1.0 + stat_bonus(PassiveData.Stat.MOVE_SPEED) / 100.0)


## Multiplier applied to the damage of every weapon.
func damage_multiplier() -> float:
	return 1.0 + stat_bonus(PassiveData.Stat.DAMAGE) / 100.0


## Multiplier applied to the cooldown of every weapon (never below 10%).
func cooldown_multiplier() -> float:
	return maxf(1.0 - stat_bonus(PassiveData.Stat.COOLDOWN) / 100.0, 0.1)


func pickup_radius() -> float:
	return data.pickup_radius


## Sum of the bonuses of every owned passive that improves `stat`.
func stat_bonus(stat: PassiveData.Stat) -> float:
	var total: float = 0.0
	for passive: PassiveData in _passive_levels:
		if passive.stat == stat:
			total += passive.value_at(_passive_levels[passive])
	return total


# --- Weapons ---

## Level of a weapon (0 when the player doesn't have it).
func weapon_level(weapon_data: WeaponData) -> int:
	for weapon: Weapon in get_weapons():
		if weapon.data == weapon_data:
			return weapon.level
	return 0


func weapon_count() -> int:
	return get_weapons().size()


## Adds the weapon at level 1, or raises it one level if already owned.
func gain_weapon(weapon_data: WeaponData) -> void:
	for weapon: Weapon in get_weapons():
		if weapon.data == weapon_data:
			weapon.level_up()
			return
	add_weapon(weapon_data)


# --- Passives ---

## Level of a passive (0 when the player doesn't have it).
func passive_level(passive: PassiveData) -> int:
	return _passive_levels.get(passive, 0)


func passive_count() -> int:
	return _passive_levels.size()


## Adds the passive at level 1, or raises it one level if already owned.
func gain_passive(passive: PassiveData) -> void:
	var old_max_health: int = max_health()
	var level: int = mini(passive_level(passive) + 1, passive.max_level())
	_passive_levels[passive] = level
	# More max health also heals by the same amount.
	var gained_health: int = max_health() - old_max_health
	if gained_health != 0:
		health = clampi(health + gained_health, 1, max_health())
		Events.player_health_changed.emit(health, max_health())
	Events.passive_changed.emit(passive.name_key, level)


## Gives the player a new weapon at level 1.
func add_weapon(weapon_data: WeaponData) -> Weapon:
	var weapon: Weapon = weapon_data.scene.instantiate()
	weapon.setup(weapon_data, self)
	_weapons.add_child(weapon)
	# Deferred so listeners that become ready after the player also get it.
	# Deferred so listeners that aren't ready yet still get it; reads the level
	# when it runs, in case the weapon leveled up in the meantime.
	(func() -> void: Events.weapon_changed.emit(weapon_data.name_key, weapon.level)).call_deferred()
	return weapon


func get_weapons() -> Array[Weapon]:
	var result: Array[Weapon] = []
	for child: Node in _weapons.get_children():
		if child is Weapon:
			result.append(child)
	return result


## Debug: raises every weapon by one level.
## Name key of the signature weapon, for the auto aim label.
func _signature_name_key() -> StringName:
	return data.starting_weapon.name_key if data.starting_weapon != null else &""


func debug_level_up_weapons() -> void:
	for weapon: Weapon in get_weapons():
		weapon.level_up()


## Applies damage unless the player is invulnerable (just hit, god mode or
## dead). Returns whether the hit landed.
func take_damage(amount: int) -> bool:
	if not is_alive() or god_mode or _in_transition or _invulnerable_time > 0.0:
		return false
	health = maxi(health - amount, 0)
	_invulnerable_time = data.hurt_invulnerability
	Events.player_health_changed.emit(health, max_health())
	if feedback != null:
		Events.screen_shake.emit(feedback.hurt_shake)
	if health == 0:
		_die()
	else:
		_hurt_age = 0.0
		set_process(true)
	return true


func _die() -> void:
	set_physics_process(false)
	set_process(false)
	velocity = Vector2.ZERO
	_sprite.pause()
	_sprite.modulate = DEAD_COLOR
	Events.player_died.emit()


## Hurt reaction: a short red flash, then blinking (alternating opacity) for
## the rest of the invulnerability, so it's clear when hits count again.
func _process(delta: float) -> void:
	_hurt_age += delta
	if _hurt_age >= data.hurt_invulnerability or feedback == null:
		_sprite.modulate = Color.WHITE
		set_process(false)
		return
	if _hurt_age < feedback.hurt_flash_time:
		_sprite.modulate = feedback.hurt_flash_color
		return
	var faded: bool = int((_hurt_age - feedback.hurt_flash_time) / feedback.hurt_blink_interval) % 2 == 0
	_sprite.modulate = Color(1.0, 1.0, 1.0, feedback.hurt_blink_alpha if faded else 1.0)


## Plays an animation in the current facing direction. When only the direction
## changes, keeps the current frame so the walk cycle doesn't restart.
func _play(animation: StringName, fps: float) -> void:
	var anim_name: StringName = _sprite_set.resolve(animation, _facing)
	if _sprite.animation == anim_name and _sprite.is_playing() and animation == _current_animation:
		return

	var keep_phase: bool = animation == _current_animation
	var frame: int = _sprite.frame
	var progress: float = _sprite.frame_progress

	_sprite.play(anim_name, fps)
	_sprite.offset = _sprite_set.offsets.get(anim_name, Vector2.ZERO)
	if keep_phase:
		var last_frame: int = _sprite_set.frames.get_frame_count(anim_name) - 1
		_sprite.set_frame_and_progress(mini(frame, last_frame), progress)
	_current_animation = animation


## An animation the transition draws itself (pixel by pixel), with what it
## needs to align and play it.
class Reaction:
	extends RefCounted

	var textures: Array[Texture2D] = []
	## Top-left corner of an unmirrored frame relative to the feet.
	var offset: Vector2 = Vector2.ZERO
	var mirrored: bool = false
	var fps: float = 12.0
	var start_frame: int = 0
	var loop_from: int = 0

	## Frame shown `seconds` after it starts: once from start_frame, then
	## looping from loop_from to the last frame.
	func frame_at(seconds: float) -> int:
		var count: int = textures.size()
		if count == 0:
			return 0
		var start: int = clampi(start_frame, 0, count - 1)
		var loop_start: int = clampi(loop_from, start, count - 1)
		var step: int = floori(maxf(seconds, 0.0) * fps)
		if start + step < loop_start:
			return start + step
		return loop_start + (start + step - loop_start) % (count - loop_start)
