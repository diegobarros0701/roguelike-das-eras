class_name FpsCounter
extends CanvasLayer
## Debug overlay showing frames per second in the top-left corner.
## Only shown in debug builds (running from the editor or a debug export).

var _last_fps: int = -1

@onready var _label: Label = $Label


func _ready() -> void:
	visible = OS.is_debug_build()
	set_process(visible)


func _process(_delta: float) -> void:
	var fps: int = roundi(Engine.get_frames_per_second())
	if fps == _last_fps:
		return
	_last_fps = fps
	_label.text = tr("DEBUG_FPS").format({"fps": fps})
