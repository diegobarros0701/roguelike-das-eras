class_name PlayerSilhouette
extends Sprite2D
## The player's silhouette, drawn over everything else (z_index 1) while an
## enemy stands in front of them, so they never get lost in the horde. A copy
## of the frame the player is showing, drawn by silhouette.gdshader: outline
## and dither. Hidden (and nothing to do) when nobody covers the player.

## The player's sprite (frame, offset and visibility are copied from it).
@export var source: AnimatedSprite2D
@export var style: SilhouetteStyle

var _enemies: EnemyManager


func _ready() -> void:
	hide()
	centered = false
	_enemies = get_tree().get_first_node_in_group(EnemyManager.GROUP)
	if style == null or source == null:
		push_error("PlayerSilhouette needs a source and a style")
		set_process(false)
		return
	var shader_material: ShaderMaterial = material as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter(&"outline_color", style.outline_color)
		shader_material.set_shader_parameter(&"fill_color", style.fill_color)
		shader_material.set_shader_parameter(&"fill_density", style.fill_density)
		shader_material.set_shader_parameter(&"only_where_covered", style.only_where_covered)


func _process(_delta: float) -> void:
	var feet: Vector2 = global_position
	var covered: bool = source.visible and source.sprite_frames != null and _enemies != null \
			and _enemies.any_in_rect(Rect2(feet.x - style.cover_half_width, feet.y + 0.5,
					style.cover_half_width * 2.0, style.cover_depth))
	# Only where covered: while the player blinks see-through after a hit,
	# their pixels can't be told from what covers them (every pixel would
	# count as covered), so the silhouette blinks along with them.
	if covered and style.only_where_covered and source.modulate.a < 0.99:
		covered = false
	visible = covered
	if not covered:
		return
	texture = source.sprite_frames.get_frame_texture(source.animation, source.frame)
	# Through offset, never position: with physics interpolation a position
	# change slides over a physics step, the copy drifts off the player's
	# pixels by a fraction of a pixel and every pixel counts as covered
	# (seen when an animation with another alignment starts).
	offset = source.position + source.offset
	flip_h = source.flip_h
	if style.only_where_covered:
		# The flash color and blinking of the player's sprite change its pixels.
		(material as ShaderMaterial).set_shader_parameter(&"source_modulate", source.modulate)
