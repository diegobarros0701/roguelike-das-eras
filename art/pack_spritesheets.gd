extends SceneTree
## Builds the archive spritesheets in art/ from the loose frames the game uses.
## Each animation has a folder, art/<Character>/<animation>_<direction>/, with
## the sheet and its recipe next to it, a .json with the same name: the script
## reads `source`, `columns` and `files` (optional: the frames to use, in this
## order, when they aren't called frame_NNN.png), and writes back `cell`, `rows`
## and `frame_count`. Everything else in the recipe is left as it is. A .json
## without `source` isn't a recipe (e.g. boneco.json) and is ignored.
##
## The frames are the original and the sheet is a copy: never edit the sheet,
## it is overwritten here.
##
## Usage: Godot --headless --path . -s res://art/pack_spritesheets.gd
## It rebuilds every sheet and says which ones changed. Exit code 1 on errors.

const SHEETS_FOLDER: String = "res://art"
const DEFAULT_COLUMNS: int = 8

var _failed: bool = false


func _initialize() -> void:
	for recipe_path: String in _recipes_in(SHEETS_FOLDER):
		_build(recipe_path)
	quit(1 if _failed else 0)


func _recipes_in(folder: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() == "json":
			found.append(folder.path_join(file))
	for subfolder: String in DirAccess.get_directories_at(folder):
		found.append_array(_recipes_in(folder.path_join(subfolder)))
	return found


func _build(recipe_path: String) -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(recipe_path))
	if not parsed is Dictionary:
		_fail(recipe_path, "is not a valid JSON object")
		return
	var recipe: Dictionary = parsed
	if not recipe.has("source"):
		return
	var source: String = str(recipe["source"])
	var files: PackedStringArray = _frame_files(source)
	if recipe.has("files"):
		files.clear()
		var listed: Array = recipe["files"]
		for file: Variant in listed:
			files.append(str(file))
	var frames: Array[Image] = _load_frames(source, files)
	if frames.is_empty():
		_fail(recipe_path, "has no frames in '%s'" % source)
		return

	var cell: Vector2i = frames[0].get_size()
	for frame: Image in frames:
		if frame.get_size() != cell:
			_fail(recipe_path, "has frames of different sizes")
			return
	for key: String in ["frame_ms", "frame_names"]:
		if recipe.has(key):
			var values: Array = recipe[key]
			if values.size() != frames.size():
				_fail(recipe_path, "has %d frames but %d values in '%s'" % [frames.size(), values.size(), key])
				return

	var columns: int = maxi(int(str(recipe.get("columns", DEFAULT_COLUMNS))), 1)
	var rows: int = ceili(float(frames.size()) / columns)
	var sheet: Image = Image.create_empty(cell.x * columns, cell.y * rows, false, Image.FORMAT_RGBA8)
	for index: int in frames.size():
		var at: Vector2i = Vector2i(index % columns, floori(float(index) / columns)) * cell
		sheet.blit_rect(frames[index], Rect2i(Vector2i.ZERO, cell), at)

	recipe["columns"] = columns
	recipe["rows"] = rows
	recipe["frame_count"] = frames.size()
	recipe["cell"] = [cell.x, cell.y]
	_save(recipe_path, recipe, sheet)


## Every frame_NNN.png of the folder, in order.
func _frame_files(folder: String) -> PackedStringArray:
	var files: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.begins_with("frame_") and file.get_extension() == "png":
			files.append(file)
	files.sort()
	return files


## Read from the PNGs themselves, not from the imported textures, so it works
## before the editor imports them. Empty if any of them can't be read.
func _load_frames(folder: String, files: PackedStringArray) -> Array[Image]:
	var frames: Array[Image] = []
	for file: String in files:
		var image: Image = Image.new()
		var error: Error = image.load_png_from_buffer(FileAccess.get_file_as_bytes(folder.path_join(file)))
		if error != OK:
			return []
		image.convert(Image.FORMAT_RGBA8)
		frames.append(image)
	return frames


## Only writes what changed, so Git doesn't show sheets that are the same.
func _save(recipe_path: String, recipe: Dictionary, sheet: Image) -> void:
	var sheet_path: String = recipe_path.get_basename() + ".png"
	var changed: bool = true
	if FileAccess.file_exists(sheet_path):
		var old: Image = Image.new()
		if old.load_png_from_buffer(FileAccess.get_file_as_bytes(sheet_path)) == OK:
			old.convert(Image.FORMAT_RGBA8)
			changed = old.get_size() != sheet.get_size() or old.get_data() != sheet.get_data()
	if changed and sheet.save_png(sheet_path) != OK:
		_fail(recipe_path, "could not save the sheet")
		return

	var text: String = _to_text(recipe)
	if text != FileAccess.get_file_as_string(recipe_path):
		var file: FileAccess = FileAccess.open(recipe_path, FileAccess.WRITE)
		if file == null:
			_fail(recipe_path, "could not save the recipe")
			return
		file.store_string(text)
		file.close()
	print("%s: %s" % ["updated" if changed else "unchanged", sheet_path])


## One key per line and lists in a single line, easy to read and to diff.
## JSON numbers are read as floats: whole ones are written back as integers.
func _to_text(recipe: Dictionary) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for key: String in recipe:
		lines.append("\t%s: %s" % [JSON.stringify(key), _value_text(recipe[key])])
	return "{\n%s\n}\n" % ",\n".join(lines)


func _value_text(value: Variant) -> String:
	if value is Array:
		var items: PackedStringArray = PackedStringArray()
		var list: Array = value
		for item: Variant in list:
			items.append(_value_text(item))
		return "[%s]" % ", ".join(items)
	if value is float:
		var number: float = value
		if number == floorf(number):
			return str(int(number))
	return JSON.stringify(value)


func _fail(recipe_path: String, problem: String) -> void:
	_failed = true
	printerr("%s %s" % [recipe_path, problem])
