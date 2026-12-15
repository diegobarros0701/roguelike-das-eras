class_name Hud
extends CanvasLayer
## In-game HUD: XP bar across the top of the screen, the health bar under it,
## the character level and whether auto aim is on. The health bar updates
## itself from Events.player_health_changed.

## The countdown turns this color in its last seconds.
const PORTAL_WARNING_SECONDS: int = 10
const PORTAL_WARNING_COLOR: Color = Color(1.0, 0.45, 0.4)

@onready var _xp_bar: ProgressBar = $XpBar
@onready var _level_label: Label = $LevelLabel
@onready var _aim_label: Label = $AimLabel
@onready var _portal_label: Label = $PortalLabel

## Last whole second shown by the portal countdown (the text is rebuilt only
## when it changes).
var _portal_seconds: int = -1


func _ready() -> void:
	Events.experience_changed.connect(_on_experience_changed)
	Events.auto_aim_changed.connect(_on_auto_aim_changed)
	Events.portal_countdown.connect(_on_portal_countdown)
	Events.portal_closed.connect(_portal_label.hide)
	_portal_label.hide()


func _on_experience_changed(current: int, required: int, level: int) -> void:
	_xp_bar.max_value = required
	_xp_bar.value = current
	_level_label.text = tr(&"UI_LEVEL").format({"level": level})


## Countdown of the portal deadline; turns red in the last seconds.
func _on_portal_countdown(seconds_left: float) -> void:
	var seconds: int = ceili(seconds_left)
	if seconds == _portal_seconds and _portal_label.visible:
		return
	_portal_seconds = seconds
	_portal_label.show()
	_portal_label.text = tr(&"UI_PORTAL_COUNTDOWN").format({"seconds": seconds})
	_portal_label.modulate = PORTAL_WARNING_COLOR if seconds <= PORTAL_WARNING_SECONDS else Color.WHITE


func _on_auto_aim_changed(enabled: bool) -> void:
	_aim_label.text = tr(&"UI_AUTO_AIM_ON" if enabled else &"UI_AUTO_AIM_OFF")
