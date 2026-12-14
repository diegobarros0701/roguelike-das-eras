class_name Player
extends CharacterBody2D
## Playable character: moves freely in 8 directions, shows the sprite facing
## the closest available direction, takes damage and dies.

const HURT_FLASH_COLOR: Color = Color(1.0, 0.35, 0.35)
const DEAD_COLOR: Color = Color(0.45, 0.45, 0.45)

@export var data: CharacterData

var health: int = 0
## Direction of the last movement (normalized). Weapons that aim "where the
## player is going" use it; it keeps its value while standing still.
var aim_direction: Vector2 = Vector2.DOWN
## Debug: ignores all damage.
var god_mode: bool = false:
	set(value):
		god_mode = value
		Events.player_god_mode_changed.emit(god_mode)

var _sprite_set: PixelLabSpriteSet
var _facing: StringName = Directions.DEFAULT
var _current_animation: StringName = &""
var _invulnerable_time: float = 0.0
var _flash_tween: Tween

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _weapons: Node2D = $Weapons


func _ready() -> void:
	_sprite_set = PixelLabSpriteSet.load_from_metadata(data.sprite_metadata_path, data.sprite_state_index)
	_sprite.sprite_frames = _sprite_set.frames
	health = data.max_health
	# Deferred so listeners that become ready after the player also get it.
	Events.player_health_changed.emit.call_deferred(health, data.max_health)
	_play(data.idle_animation, data.idle_fps)
	if data.starting_weapon != null:
		add_weapon(data.starting_weapon)


func _physics_process(delta: float) -> void:
	_invulnerable_time = maxf(_invulnerable_time - delta, 0.0)

	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = input * data.move_speed
	move_and_slide()

	if input.is_zero_approx():
		_play(data.idle_animation, data.idle_fps)
	else:
		aim_direction = input.normalized()
		_facing = Directions.from_vector(input)
		_play(data.move_animation, data.move_fps)


func is_alive() -> bool:
	return health > 0


## Gives the player a new weapon at level 1.
func add_weapon(weapon_data: WeaponData) -> Weapon:
	var weapon: Weapon = weapon_data.scene.instantiate()
	weapon.setup(weapon_data, self)
	_weapons.add_child(weapon)
	# Deferred so listeners that become ready after the player also get it.
	Events.weapon_changed.emit.call_deferred(weapon_data.name_key, weapon.level)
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


## Applies damage unless the player is invulnerable (just hit, god mode or dead).
func take_damage(amount: int) -> void:
	if not is_alive() or god_mode or _invulnerable_time > 0.0:
		return
	health = maxi(health - amount, 0)
	_invulnerable_time = data.hurt_invulnerability
	Events.player_health_changed.emit(health, data.max_health)
	if health == 0:
		_die()
	else:
		_flash()


func _die() -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO
	_sprite.pause()
	_sprite.modulate = DEAD_COLOR
	Events.player_died.emit()


func _flash() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_sprite.modulate = HURT_FLASH_COLOR
	_flash_tween = create_tween()
	_flash_tween.tween_property(_sprite, "modulate", Color.WHITE, data.hurt_invulnerability)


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
