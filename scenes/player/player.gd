class_name Player
extends CharacterBody2D
## Playable character: moves freely in 8 directions and shows the sprite
## facing the closest available direction.

@export var data: CharacterData

var _sprite_set: PixelLabSpriteSet
var _facing: StringName = Directions.DEFAULT
var _current_animation: StringName = &""

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_sprite_set = PixelLabSpriteSet.load_from_metadata(data.sprite_metadata_path, data.sprite_state_index)
	_sprite.sprite_frames = _sprite_set.frames
	_play(data.idle_animation, data.idle_fps)


func _physics_process(_delta: float) -> void:
	var input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = input * data.move_speed
	move_and_slide()

	if input.is_zero_approx():
		_play(data.idle_animation, data.idle_fps)
	else:
		_facing = Directions.from_vector(input)
		_play(data.move_animation, data.move_fps)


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
