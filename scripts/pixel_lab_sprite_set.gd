class_name PixelLabSpriteSet
extends RefCounted
## Animations of one PixelLab character state, built from the export's
## metadata.json and ready to use in an AnimatedSprite2D.
##
## Each animation is named "<animation>_<direction>" in snake_case,
## e.g. "walking_south_east". Every animation is stored at 1 FPS; the real
## speed is passed when playing (AnimatedSprite2D.play(name, fps)).
##
## Frames are aligned by the feet: for each animation and direction, `offsets`
## holds the sprite offset that puts the typical lowest pixel of the frames
## (the feet line) on the node origin.

## Loaded sets, shared by every instance (e.g. all wolves use the same one).
static var _cache: Dictionary[String, PixelLabSpriteSet] = {}

var frames: SpriteFrames = SpriteFrames.new()
var offsets: Dictionary[StringName, Vector2] = {}


## Loads (or returns from cache) the animations of one state of a PixelLab export.
static func load_from_metadata(metadata_path: String, state_index: int = 0) -> PixelLabSpriteSet:
	var cache_key: String = "%s#%d" % [metadata_path, state_index]
	if _cache.has(cache_key):
		return _cache[cache_key]

	var sprite_set: PixelLabSpriteSet = PixelLabSpriteSet.new()
	sprite_set.frames.remove_animation(&"default")

	var metadata: Dictionary = _read_json(metadata_path)
	var states: Array = metadata.get("states", [])
	if state_index < 0 or state_index >= states.size():
		push_error("PixelLab metadata %s has no state %d" % [metadata_path, state_index])
		return sprite_set

	var state: Dictionary = states[state_index]
	var state_frames: Dictionary = state.get("frames", {})
	var animations: Dictionary = state_frames.get("animations", {})
	var base_dir: String = metadata_path.get_base_dir()
	for animation_key: String in animations:
		var directions: Dictionary = animations[animation_key]
		for direction_key: String in directions:
			var frame_paths: Array = directions[direction_key]
			sprite_set._add_animation(StringName(animation_key), StringName(direction_key), base_dir, frame_paths)

	_cache[cache_key] = sprite_set
	return sprite_set


## A stand-in for a character without sprites yet: one still frame with a
## simple shape (an oval body, a darker outline and an accent "eye"), used for
## every active direction of `animation`. Cached by `key`.
static func placeholder(key: String, size: Vector2i, color: Color, accent: Color, animation: StringName) -> PixelLabSpriteSet:
	var cache_key: String = "placeholder#%s" % key
	if _cache.has(cache_key):
		return _cache[cache_key]
	var sprite_set: PixelLabSpriteSet = PixelLabSpriteSet.new()
	sprite_set.frames.remove_animation(&"default")
	var texture: ImageTexture = ImageTexture.create_from_image(_placeholder_image(size, color, accent))
	for direction: StringName in Directions.ACTIVE:
		var anim_name: StringName = animation_name(animation, direction)
		sprite_set.frames.add_animation(anim_name)
		sprite_set.frames.set_animation_speed(anim_name, 1.0)
		sprite_set.frames.add_frame(anim_name, texture)
		# Feet (the bottom row) on the node origin, like the exported sprites.
		sprite_set.offsets[anim_name] = Vector2(-floorf(size.x / 2.0), -size.y)
	_cache[cache_key] = sprite_set
	return sprite_set


static func _placeholder_image(size: Vector2i, color: Color, accent: Color) -> Image:
	var image: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var half: Vector2 = Vector2(size) / 2.0
	var outline: Color = color.darkened(0.55)
	for y: int in size.y:
		for x: int in size.x:
			var dx: float = (x + 0.5 - half.x) / half.x
			var dy: float = (y + 0.5 - half.y) / half.y
			if dx * dx + dy * dy > 1.0:
				continue
			var inner_x: float = (x + 0.5 - half.x) / maxf(half.x - 1.0, 0.5)
			var inner_y: float = (y + 0.5 - half.y) / maxf(half.y - 1.0, 0.5)
			var is_edge: bool = inner_x * inner_x + inner_y * inner_y > 1.0
			# Lighter top half, darker bottom half: reads as a rounded body.
			var fill: Color = color.lightened(0.15) if y < half.y else color
			image.set_pixel(x, y, outline if is_edge else fill)
	# Eye: 2x1 accent pixels a little above the middle.
	var eye_y: int = maxi(floori(half.y) - 2, 1)
	var eye_x: int = floori(half.x) - 1
	for x: int in range(eye_x, mini(eye_x + 2, size.x)):
		image.set_pixel(x, eye_y, accent)
	return image


## Name of the SpriteFrames animation for a PixelLab animation and direction.
static func animation_name(animation: StringName, direction: StringName) -> StringName:
	return StringName("%s_%s" % [String(animation).to_snake_case(), String(direction).replace("-", "_")])


## Returns the animation to play, falling back to another direction of the same
## animation when the requested one was not exported.
func resolve(animation: StringName, direction: StringName) -> StringName:
	var requested: StringName = animation_name(animation, direction)
	if frames.has_animation(requested):
		return requested
	for fallback_direction: StringName in Directions.ACTIVE:
		var fallback: StringName = animation_name(animation, fallback_direction)
		if frames.has_animation(fallback):
			return fallback
	push_error("Animation %s not found in sprite set" % requested)
	return requested


## Like resolve(), but when the direction wasn't exported, picks the exported
## direction closest in angle (for animations made with only 2 or 4 directions,
## such as deaths). Returns an empty name if the animation doesn't exist at all.
func resolve_nearest(animation: StringName, direction: StringName) -> StringName:
	var requested: StringName = animation_name(animation, direction)
	if frames.has_animation(requested):
		return requested
	var wanted_degrees: float = Directions.ANGLES_DEGREES[direction] if Directions.ANGLES_DEGREES.has(direction) else 90.0
	var wanted: float = deg_to_rad(wanted_degrees)
	var best: StringName = &""
	var best_distance: float = INF
	for candidate: StringName in Directions.ANGLES_DEGREES:
		var anim_name: StringName = animation_name(animation, candidate)
		if not frames.has_animation(anim_name):
			continue
		var distance: float = absf(angle_difference(wanted, deg_to_rad(Directions.ANGLES_DEGREES[candidate])))
		if distance < best_distance:
			best_distance = distance
			best = anim_name
	return best


func _add_animation(animation: StringName, direction: StringName, base_dir: String, frame_paths: Array) -> void:
	var anim_name: StringName = animation_name(animation, direction)
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, 1.0)
	frames.set_animation_loop(anim_name, true)

	var feet_rows: Array[int] = []
	var width: int = 0
	for relative_path: Variant in frame_paths:
		var texture: Texture2D = load(base_dir.path_join(str(relative_path)))
		if texture == null:
			push_error("Missing frame %s" % relative_path)
			continue
		frames.add_frame(anim_name, texture)
		width = texture.get_width()
		var image: Image = texture.get_image()
		if image != null:
			feet_rows.append(image.get_used_rect().end.y)

	var feet_y: int = _texture_height_fallback(frames, anim_name)
	if not feet_rows.is_empty():
		feet_rows.sort()
		feet_y = feet_rows[floori(feet_rows.size() / 2.0)]
	offsets[anim_name] = Vector2(-floorf(width / 2.0), -feet_y)


## Used when frame images can't be read: assume the feet touch the canvas bottom.
static func _texture_height_fallback(sprite_frames: SpriteFrames, anim_name: StringName) -> int:
	if sprite_frames.get_frame_count(anim_name) == 0:
		return 0
	return sprite_frames.get_frame_texture(anim_name, 0).get_height()


static func _read_json(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	push_error("Could not read JSON file %s" % path)
	return {}
