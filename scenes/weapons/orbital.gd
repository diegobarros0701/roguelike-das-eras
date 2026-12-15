class_name Orbital
extends AreaWeapon
## Ataque orbital (provisional name): a strike from the sky on a random enemy
## visible on screen (it doesn't use the aim). Sequence of AreaWeapon:
## 1. warning: the area appears on the ground as a 2:1 ellipse, a dashed
##    magenta ring closes in to its size and a thin line of light lights up
##    from the top of the screen down to its center;
## 2. on: a column of light stands from the top of the screen to the ground,
##    hitting everyone in the area in pulses;
## 3. off: the column thins in steps.
## The point is fixed where the warning started (it doesn't follow the enemy).
## Everything is drawn by code on the game's pixel grid; the look is in
## `style`.


func _on_warning() -> void:
	Events.sound_requested.emit(&"orbital_warning", _center)


func _on_land() -> void:
	super()
	Events.sound_requested.emit(&"orbital_impact", _center)
	Events.sound_requested.emit(&"orbital_hum", _center)


func _on_off() -> void:
	Events.sound_requested.emit(&"orbital_off", _center)


func _draw_ground(canvas: Node2D) -> void:
	if _stats == null:
		return
	if _visual < _on_start:
		_draw_warning_ground(canvas)
	elif _visual < _on_end:
		draw_ground_ellipse(canvas, _center, _radius, style.lit_fill_color, true)
		draw_ground_ellipse(canvas, _center, _radius, style.area_edge_color, false)
	else:
		var alpha: float = stepped(1.0 - off_progress(), style.fade_steps)
		draw_ground_ellipse(canvas, _center, _radius, Color(style.area_edge_color, style.area_edge_color.a * alpha), false)


## The area and the dashed ring closing in to it.
func _draw_warning_ground(canvas: Node2D) -> void:
	var progress: float = warning_progress()
	draw_ground_ellipse(canvas, _center, _radius, style.area_fill_color, true)
	draw_ground_ellipse(canvas, _center, _radius, style.area_edge_color, false)
	var ring: float = _radius * (1.0 + style.ring_start_scale * (1.0 - progress))
	var crawl: int = floori(_visual * 30.0)
	draw_dashed_ellipse(canvas, _center, roundf(ring), style.ring_dash, style.ring_gap, crawl, style.ring_color)


func _draw_sky(canvas: Node2D) -> void:
	if _stats == null:
		return
	var top: float = floorf(visible_rect().position.y) - 8.0
	if _visual < _on_start:
		# The line of light grows down from the top and flickers.
		var progress: float = warning_progress()
		if floori(_visual / maxf(style.sky_line_flicker, 0.001)) % 3 == 2:
			return
		var bottom: float = lerpf(top, _center.y, progress)
		canvas.draw_rect(Rect2(_center.x, top, 1.0, maxf(bottom - top, 1.0)), style.sky_line_color)
	elif _visual < _on_end:
		_draw_column(canvas, top, style.column_width(level))
	else:
		# Off: the column thins in steps.
		var width: int = style.column_width(level)
		var thin: int = roundi(width * (1.0 - off_progress()))
		if thin > 0:
			_draw_column(canvas, top, thin)


## A column of light from `top` down to the center: cyan edges and a white
## core.
func _draw_column(canvas: Node2D, top: float, width: int) -> void:
	var left: float = _center.x - floorf(width / 2.0)
	canvas.draw_rect(Rect2(left, top, width, _center.y - top + 1.0), style.column_edge_color)
	var core: int = maxi(roundi(width * style.column_core_fraction), 1)
	canvas.draw_rect(Rect2(_center.x - floorf(core / 2.0), top, core, _center.y - top + 1.0), style.column_core_color)
