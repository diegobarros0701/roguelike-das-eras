class_name DebugResolution
extends RefCounted
## Debug only: switches the base resolution (the window's content scale size)
## between a few sizes, to compare how big the characters look and how much
## of the world shows. The stretch mode, the integer scale and the "expand"
## aspect stay as in Project Settings; only the base size changes, at once and
## without restarting the run (it lives on the window, so it also survives a
## restart). The game numbers do not change.

## The first one is the project's base (Project Settings → Display → Window);
## the others are the old base (640×360) and one in between, to compare.
const SIZES: Array[Vector2i] = [Vector2i(960, 540), Vector2i(640, 360), Vector2i(800, 450)]


## Moves the window to the next base size in SIZES (after the last, the first).
static func cycle(window: Window) -> void:
	var index: int = SIZES.find(window.content_scale_size)
	window.content_scale_size = SIZES[(index + 1) % SIZES.size()]


## The integer zoom the window is using for its base size.
static func scale_of(window: Window) -> int:
	var base: Vector2i = window.content_scale_size
	if base.x <= 0 or base.y <= 0:
		return 1
	@warning_ignore("integer_division")
	return maxi(1, mini(window.size.x / base.x, window.size.y / base.y))
