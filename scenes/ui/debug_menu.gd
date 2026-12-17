class_name DebugMenu
extends CanvasLayer
## Debug menu (debug builds only): Esc pauses the game and opens it with the
## same options as the buttons on the side of the screen, so they can be set
## calmly; Esc again (or Resume) closes it and resumes.

const PAUSE_ID: StringName = &"debug_menu"

var _list: DebugCommandList


func _ready() -> void:
	layer = 101
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 9)
	panel.add_child(box)
	var title: Label = Label.new()
	title.text = "DEBUG_MENU_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", 18)
	box.add_child(title)
	_list = DebugCommandList.new()
	_list.columns = 2
	_list.font_size = 15
	_list.add_theme_constant_override(&"h_separation", 24)
	box.add_child(_list)
	var resume: Button = Button.new()
	resume.text = "DEBUG_MENU_RESUME"
	resume.focus_mode = Control.FOCUS_NONE
	resume.add_theme_font_size_override(&"font_size", 15)
	resume.pressed.connect(close)
	box.add_child(resume)


func set_commands(commands: Array[DebugCommand]) -> void:
	_list.set_commands(commands)


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func open() -> void:
	visible = true
	GameSpeed.pause(PAUSE_ID)


func close() -> void:
	visible = false
	GameSpeed.unpause(PAUSE_ID)
