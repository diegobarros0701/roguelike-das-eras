class_name Player
extends CharacterBody2D
## Playable character: moves freely in 8 directions, shows the sprite facing
## the closest available direction, takes damage and dies. Owns the weapons
## (child nodes) and the passive levels, and computes the final attributes.

const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45)

@export var data: CharacterData
## Look of the hurt reaction (flash, blinking, shake).
@export var feedback: CombatFeedback

var health: int = 0
## Direction the player is looking: the last movement (normalized). It keeps
## its value while standing still.
var facing_direction: Vector2 = Vector2.DOWN
## On: weapons aim at the closest enemy. Off: they aim where the player looks.
## Holding the mouse button aims at the mouse in both cases (see Weapon).
var auto_aim: bool = true:
	set(value):
		auto_aim = value
		Events.auto_aim_changed.emit(auto_aim)
## Debug: ignores all damage.
var god_mode: bool = false:
	set(value):
		god_mode = value
		Events.player_god_mode_changed.emit(god_mode)

var _sprite_set: PixelLabSpriteSet
var _facing: StringName = Directions.DEFAULT
var _current_animation: StringName = &""
var _invulnerable_time: float = 0.0
## Seconds since the last hit (drives the red flash and the blinking).
var _hurt_age: float = INF
## Level of each owned passive.
var _passive_levels: Dictionary[PassiveData, int] = {}
## While pulled (by the portal), the player moves toward this point on its own,
## ignores input and takes no damage.
var _pulled: bool = false
var _pull_target: Vector2 = Vector2.ZERO
var _pull_speed: float = 0.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _weapons: Node2D = $Weapons


func _ready() -> void:
	_sprite_set = PixelLabSpriteSet.load_from_metadata(data.sprite_metadata_path, data.sprite_state_index)
	_sprite.sprite_frames = _sprite_set.frames
	health = max_health()
	# Deferred so listeners that become ready after the player also get it.
	Events.player_health_changed.emit.call_deferred(health, max_health())
	_play(data.idle_animation, data.idle_fps)
	set_process(false)
	Events.auto_aim_changed.emit.call_deferred(auto_aim)
	if data.starting_weapon != null:
		add_weapon(data.starting_weapon)


func _physics_process(delta: float) -> void:
	_invulnerable_time = maxf(_invulnerable_time - delta, 0.0)

	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = input * move_speed()
	if _pulled:
		var to_target: Vector2 = _pull_target - global_position
		var distance: float = to_target.length()
		input = to_target / distance if distance > 0.5 else Vector2.ZERO
		# Never overshoot the target in one tick.
		velocity = input * minf(_pull_speed, distance / maxf(delta, 0.0001))
	move_and_slide()

	if input.is_zero_approx():
		_play(data.idle_animation, data.idle_fps)
	else:
		facing_direction = input.normalized()
		_facing = Directions.from_vector(input)
		_play(data.move_animation, data.move_fps)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_auto_aim"):
		auto_aim = not auto_aim


## Moves the player toward `target` at `speed`, ignoring input and damage,
## until stop_pull() is called.
func pull_toward(target: Vector2, speed: float) -> void:
	_pulled = true
	_pull_target = target
	_pull_speed = speed


func stop_pull() -> void:
	_pulled = false


func is_pulled() -> bool:
	return _pulled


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
func debug_level_up_weapons() -> void:
	for weapon: Weapon in get_weapons():
		weapon.level_up()


## Applies damage unless the player is invulnerable (just hit, god mode or
## dead). Returns whether the hit landed.
func take_damage(amount: int) -> bool:
	if not is_alive() or god_mode or _pulled or _invulnerable_time > 0.0:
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
	if _sprite.animation == anim_name and _sprite.is_playing():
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
