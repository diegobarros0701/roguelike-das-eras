class_name DebugCommandList
extends GridContainer
## Clickable buttons for a list of DebugCommand, in `columns` columns. The
## texts follow the current state (refreshed each frame, only when they
## change). The buttons never take keyboard focus, so the game keys still
## work.

@export var font_size: int = 15

var _commands: Array[DebugCommand] = []
var _buttons: Array[Button] = []


func set_commands(commands: Array[DebugCommand]) -> void:
	for button: Button in _buttons:
		button.queue_free()
	_buttons.clear()
	_commands = commands
	for command: DebugCommand in commands:
		var button: Button = Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.add_theme_font_size_override(&"font_size", font_size)
		button.add_theme_constant_override(&"outline_size", 5)
		button.add_theme_color_override(&"font_outline_color", Color.BLACK)
		button.add_theme_color_override(&"font_color", Color.WHITE)
		button.add_theme_color_override(&"font_hover_color", Color(0.4, 0.95, 1.0))
		button.add_theme_color_override(&"font_pressed_color", Color(1.0, 0.5, 0.95))
		button.add_theme_constant_override(&"h_separation", 0)
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
			var box: StyleBoxEmpty = StyleBoxEmpty.new()
			box.content_margin_top = 0.0
			box.content_margin_bottom = 0.0
			box.content_margin_left = 0.0
			box.content_margin_right = 9.0
			button.add_theme_stylebox_override(state, box)
		button.pressed.connect(command.run)
		button.text = command.label()
		add_child(button)
		_buttons.append(button)


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	for k: int in _buttons.size():
		var text: String = _commands[k].label()
		if _buttons[k].text != text:
			_buttons[k].text = text
