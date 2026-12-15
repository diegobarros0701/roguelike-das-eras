class_name CameraShake
extends Camera2D
## Camera that shakes on Events.screen_shake, scaled by the player's option
## GameSettings.screen_shake (0 = off). Shakes add up to a "trauma"
## value (0..1) that fades over time; the offset grows with trauma squared,
## so small shakes stay subtle and big ones stand out.
## Framing (driven by the EraDirector during the forced pull into the portal):
## instead of following the player, the camera glides to a point it is given
## every frame, then settles back on the player. It only slides (no zoom, so
## the pixel art never deforms).

## Largest offset at full trauma, in game pixels.
@export var max_offset: float = 3.0
## Trauma lost per second.
@export var decay: float = 3.0

var _trauma: float = 0.0
var _base_offset: Vector2
var _shake: Vector2 = Vector2.ZERO
## True while framing: the camera looks at `_look` (world) instead of the
## player.
var _framing: bool = false
var _look: Vector2 = Vector2.ZERO


func _ready() -> void:
	_base_offset = offset
	Events.screen_shake.connect(add_trauma)


func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount * GameSettings.screen_shake, 1.0)


func _process(delta: float) -> void:
	if _trauma <= 0.0 and _shake == Vector2.ZERO and not _framing:
		return
	_trauma = maxf(_trauma - decay * delta, 0.0)
	if _trauma <= 0.0:
		_shake = Vector2.ZERO
	else:
		var strength: float = max_offset * _trauma * _trauma
		_shake = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
	_apply_offset()


## Glides toward a point between `subject` and `other` (feet, world) so both
## are on screen; when they don't fit, as close to it as it can while
## `subject` stays at least `margin` px inside the screen edges. `rate`: how
## fast it closes the gap (per second; higher = quicker).
func frame_between(subject: Vector2, other: Vector2, margin: float, rate: float, real_delta: float) -> void:
	var middle: Vector2 = (subject + other) * 0.5 + _base_offset
	var half: Vector2 = (get_viewport_rect().size * 0.5 - Vector2.ONE * margin).max(Vector2.ZERO)
	var center: Vector2 = subject + _base_offset
	_glide(middle.clamp(center - half, center + half), rate, real_delta)


## Glides toward `subject` (feet, world), framed like the player.
func frame_on(subject: Vector2, rate: float, real_delta: float) -> void:
	_glide(subject + _base_offset, rate, real_delta)


## Glides back onto the player and stops framing once there.
func settle(rate: float, real_delta: float) -> void:
	if not _framing:
		return
	var home: Vector2 = global_position + _base_offset
	_glide(home, rate, real_delta)
	if _look.distance_to(home) < 0.5:
		_framing = false
		_apply_offset()


func _glide(target: Vector2, rate: float, real_delta: float) -> void:
	if not _framing:
		_framing = true
		_look = global_position + _base_offset
	_look = _look.lerp(target, 1.0 - exp(-rate * real_delta))
	_apply_offset()


func _apply_offset() -> void:
	var framed: Vector2 = _look - global_position if _framing else _base_offset
	offset = framed + _shake
