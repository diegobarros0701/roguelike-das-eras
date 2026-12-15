class_name CameraShake
extends Camera2D
## Camera that shakes on Events.screen_shake, scaled by the player's option
## GameSettings.screen_shake (0 = off). Shakes add up to a "trauma"
## value (0..1) that fades over time; the offset grows with trauma squared,
## so small shakes stay subtle and big ones stand out.

## Largest offset at full trauma, in game pixels.
@export var max_offset: float = 3.0
## Trauma lost per second.
@export var decay: float = 3.0

var _trauma: float = 0.0
var _base_offset: Vector2


func _ready() -> void:
	_base_offset = offset
	Events.screen_shake.connect(add_trauma)


func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount * GameSettings.screen_shake, 1.0)


func _process(delta: float) -> void:
	if _trauma <= 0.0:
		return
	_trauma = maxf(_trauma - decay * delta, 0.0)
	if _trauma <= 0.0:
		offset = _base_offset
		return
	var strength: float = max_offset * _trauma * _trauma
	offset = _base_offset + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
