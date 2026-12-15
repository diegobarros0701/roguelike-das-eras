class_name HealthBar
extends Control
## Player health bar drawn in game pixels: current health in red and, right
## after a hit, the lost chunk in a pale color that waits a moment and then
## drains slowly, so the player sees how much a hit took. The bar shakes
## briefly on each hit. Healing (e.g. more max health) shows at once.

@export var feedback: CombatFeedback

var _current: float = 1.0
var _maximum: float = 1.0
## Health shown by the pale "lost" chunk (>= _current while it drains).
var _lost: float = 1.0
var _lost_wait: float = 0.0
var _shake_left: float = 0.0
var _shake_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.player_health_changed.connect(_on_player_health_changed)
	set_process(false)


func _on_player_health_changed(current: int, maximum: int) -> void:
	var hurt: bool = current < _current and maximum == _maximum
	_maximum = maxf(maximum, 1.0)
	_current = current
	if hurt:
		_lost_wait = feedback.health_lost_delay
		_shake_left = feedback.health_shake_time
		set_process(true)
	else:
		_lost = _current
	queue_redraw()


func _process(delta: float) -> void:
	var active: bool = false
	if _shake_left > 0.0:
		_shake_left -= delta
		var pixels: int = feedback.health_shake_pixels
		_shake_offset = Vector2(randi_range(-pixels, pixels), randi_range(-1, 1)) if _shake_left > 0.0 else Vector2.ZERO
		active = true
	if _lost > _current:
		if _lost_wait > 0.0:
			_lost_wait -= delta
		else:
			_lost = maxf(_lost - feedback.health_lost_drain * _maximum * delta, _current)
		active = true
	queue_redraw()
	if not active:
		set_process(false)


func _draw() -> void:
	var bar: Rect2 = Rect2(_shake_offset, size)
	draw_rect(bar, feedback.health_border_color)
	var inner: Rect2 = bar.grow(-1.0)
	draw_rect(inner, feedback.health_back_color)
	var lost_width: float = floorf(inner.size.x * clampf(_lost / _maximum, 0.0, 1.0))
	var fill_width: float = floorf(inner.size.x * clampf(_current / _maximum, 0.0, 1.0))
	if lost_width > fill_width:
		draw_rect(Rect2(inner.position, Vector2(lost_width, inner.size.y)), feedback.health_lost_color)
	if fill_width > 0.0:
		draw_rect(Rect2(inner.position, Vector2(fill_width, inner.size.y)), feedback.health_fill_color)
		# 1 px highlight on top, as in the rest of the pixel art.
		draw_rect(Rect2(inner.position, Vector2(fill_width, 1.0)), feedback.health_fill_color.lightened(0.3))
