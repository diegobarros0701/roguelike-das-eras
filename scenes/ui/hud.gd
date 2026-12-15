class_name Hud
extends CanvasLayer
## In-game HUD: XP bar across the top of the screen, the health bar under it,
## the character level and whether auto aim is on. The health bar updates
## itself from Events.player_health_changed.

@onready var _xp_bar: ProgressBar = $XpBar
@onready var _level_label: Label = $LevelLabel
@onready var _aim_label: Label = $AimLabel


func _ready() -> void:
	Events.experience_changed.connect(_on_experience_changed)
	Events.auto_aim_changed.connect(_on_auto_aim_changed)


func _on_experience_changed(current: int, required: int, level: int) -> void:
	_xp_bar.max_value = required
	_xp_bar.value = current
	_level_label.text = tr(&"UI_LEVEL").format({"level": level})


func _on_auto_aim_changed(enabled: bool) -> void:
	_aim_label.text = tr(&"UI_AUTO_AIM_ON" if enabled else &"UI_AUTO_AIM_OFF")
