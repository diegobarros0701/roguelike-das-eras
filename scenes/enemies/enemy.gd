class_name Enemy
extends Node2D
## Visual of one enemy. All logic (movement, health, damage) lives in
## EnemyManager; this node only draws the animated sprite. Reused via a pool.

## Above 1 brightens the sprite: light tones go white, the dark outline
## stays visible, so the enemy flashes white without losing its shape.
const HIT_FLASH_COLOR: Color = Color(3.0, 3.0, 3.0)
const HIT_FLASH_TIME: float = 0.12
## Recoil: pushed back quickly, then returns more slowly (seconds).
const RECOIL_OUT_TIME: float = 0.05
const RECOIL_BACK_TIME: float = 0.12

var _data: EnemyData
var _flash_tween: Tween
var _recoil_tween: Tween
var _sprite_set: PixelLabSpriteSet
var _facing: StringName = &""

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


## Shows this node as an enemy of the given type at a world position.
func activate(data: EnemyData, at: Vector2) -> void:
	if data != _data:
		_data = data
		_sprite_set = PixelLabSpriteSet.load_from_metadata(data.sprite_metadata_path, data.sprite_state_index)
		_sprite.sprite_frames = _sprite_set.frames
	# show() must come before the reset: on a hidden node the reset is ignored,
	# and the pooled node would "fly" from where it died to where it respawns.
	show()
	position = at
	# Don't interpolate from wherever this pooled node was before.
	reset_physics_interpolation()
	_facing = &""
	_sprite.modulate = Color.WHITE
	set_facing(Directions.DEFAULT)
	# Random start frame so a pack doesn't run in lockstep.
	_sprite.frame = randi() % maxi(_sprite_set.frames.get_frame_count(_sprite.animation), 1)


## Hides the node so it can go back to the pool.
func deactivate() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	if _recoil_tween != null:
		_recoil_tween.kill()
	_sprite.position = Vector2.ZERO
	hide()
	_sprite.stop()


## Brief tint to show the enemy was hit.
func flash() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_sprite.modulate = HIT_FLASH_COLOR
	_flash_tween = create_tween()
	_flash_tween.tween_property(_sprite, "modulate", Color.WHITE, HIT_FLASH_TIME)


## Visual knockback: the sprite moves `distance` px along `direction` and
## comes back. The enemy's real position (in EnemyManager) doesn't change.
func recoil(direction: Vector2, distance: float) -> void:
	if distance <= 0.0:
		return
	if _recoil_tween != null:
		_recoil_tween.kill()
	_recoil_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_recoil_tween.tween_property(_sprite, "position", direction * distance, RECOIL_OUT_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_property(_sprite, "position", Vector2.ZERO, RECOIL_BACK_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


## Turns the sprite to a direction, keeping the current point of the run cycle.
func set_facing(direction: StringName) -> void:
	if direction == _facing:
		return
	_facing = direction
	var anim_name: StringName = _sprite_set.resolve(_data.move_animation, direction)
	var frame: int = _sprite.frame
	var progress: float = _sprite.frame_progress
	_sprite.play(anim_name, _data.move_fps)
	_sprite.offset = _sprite_set.offsets.get(anim_name, Vector2.ZERO)
	var last_frame: int = _sprite_set.frames.get_frame_count(anim_name) - 1
	_sprite.set_frame_and_progress(mini(frame, last_frame), progress)
