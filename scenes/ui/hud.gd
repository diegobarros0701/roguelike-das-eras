class_name Hud
extends CanvasLayer
## In-game HUD: XP bar across the top of the screen, the health bar under it,
## the character level, whether auto aim is on, the game version (always, in
## the bottom-right corner), the portal countdown, the
## era's title when arriving in it and full-screen flashes. The XP bar takes
## the era's accent color. The health bar updates itself from
## Events.player_health_changed.
##
## The title and the flash count real time (they play during slow motion)
## and appear and fade in steps, never smoothly, like the other effects.

## The countdown turns this color in its last seconds.
const PORTAL_WARNING_SECONDS: int = 10
const PORTAL_WARNING_COLOR: Color = Color(1.0, 0.45, 0.4)
## Era title: seconds on screen, and seconds of each fade (in and out).
const TITLE_TIME: float = 2.4
const TITLE_FADE_TIME: float = 0.3
## Opacity steps of fades (title and flash).
const FADE_STEPS: float = 3.0
## Longest real time counted in one frame.
const MAX_FRAME_TIME: float = 0.1

@onready var _xp_bar: ProgressBar = $XpBar
@onready var _level_label: Label = $LevelLabel
@onready var _aim_label: Label = $AimLabel
@onready var _version_label: Label = $VersionLabel
@onready var _portal_label: Label = $PortalLabel
@onready var _era_title: Label = $EraTitle
@onready var _flash: ColorRect = $Flash

## Last whole second shown by the portal countdown (the text is rebuilt only
## when it changes).
var _portal_seconds: int = -1
var _title_left: float = 0.0
var _flash_left: float = 0.0
var _flash_time: float = 0.0
var _flash_color: Color = Color.WHITE
var _last_ticks: int = 0
## The XP bar's fill, duplicated so the accent color doesn't change the scene file.
var _xp_fill: StyleBoxFlat


func _ready() -> void:
	Events.experience_changed.connect(_on_experience_changed)
	Events.auto_aim_changed.connect(_on_auto_aim_changed)
	Events.portal_countdown.connect(_on_portal_countdown)
	Events.portal_closed.connect(_portal_label.hide)
	Events.era_arrived.connect(_on_era_arrived)
	Events.screen_flash.connect(_on_screen_flash)
	_version_label.text = GameVersion.label()
	_portal_label.hide()
	_era_title.hide()
	_flash.hide()
	_xp_fill = (_xp_bar.get_theme_stylebox(&"fill") as StyleBoxFlat).duplicate() as StyleBoxFlat
	_xp_bar.add_theme_stylebox_override(&"fill", _xp_fill)
	_last_ticks = Time.get_ticks_usec()
	set_process(false)


func _notification(what: int) -> void:
	# Time spent paused doesn't advance the title or the flash.
	if what == NOTIFICATION_UNPAUSED:
		_last_ticks = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var real_delta: float = GameSpeed.real_delta(minf((now - _last_ticks) / 1_000_000.0, MAX_FRAME_TIME))
	_last_ticks = now
	if _title_left > 0.0:
		_title_left = maxf(_title_left - real_delta, 0.0)
		var age: float = TITLE_TIME - _title_left
		var shown: float = minf(age, _title_left) / TITLE_FADE_TIME
		_era_title.modulate.a = _stepped(shown)
		_era_title.visible = _title_left > 0.0
	if _flash_left > 0.0:
		_flash_left = maxf(_flash_left - real_delta, 0.0)
		_flash.color = Color(_flash_color, _flash_color.a * _stepped(_flash_left / maxf(_flash_time, 0.001)))
		_flash.visible = _flash_left > 0.0
	if _title_left <= 0.0 and _flash_left <= 0.0:
		set_process(false)


func _on_era_arrived(era: EraData, announce: bool) -> void:
	_xp_fill.bg_color = era.hud_accent
	if not announce:
		return
	_era_title.text = tr(era.name_key)
	_era_title.add_theme_color_override(&"font_color", era.hud_accent.lightened(0.35))
	_title_left = TITLE_TIME
	_era_title.modulate.a = 0.0
	_era_title.show()
	_start_processing()


func _on_screen_flash(color: Color, duration: float) -> void:
	_flash_color = color
	_flash_time = duration
	_flash_left = duration
	_flash.color = color
	_flash.show()
	_start_processing()


func _start_processing() -> void:
	if not is_processing():
		_last_ticks = Time.get_ticks_usec()
		set_process(true)


## 0..1 rounded up to the fade steps (1/3, 2/3, 1).
static func _stepped(value: float) -> float:
	return ceilf(clampf(value, 0.0, 1.0) * FADE_STEPS) / FADE_STEPS


func _on_experience_changed(current: int, required: int, level: int) -> void:
	_xp_bar.max_value = required
	_xp_bar.value = current
	_level_label.text = tr(&"UI_LEVEL").format({"level": level})


## Countdown of the portal deadline; turns red in the last seconds.
func _on_portal_countdown(seconds_left: float) -> void:
	if seconds_left < 0.0:
		_portal_label.hide()
		return
	var seconds: int = ceili(seconds_left)
	if seconds == _portal_seconds and _portal_label.visible:
		return
	_portal_seconds = seconds
	_portal_label.show()
	_portal_label.text = tr(&"UI_PORTAL_COUNTDOWN").format({"seconds": seconds})
	_portal_label.modulate = PORTAL_WARNING_COLOR if seconds <= PORTAL_WARNING_SECONDS else Color.WHITE


## Auto aim is only for the signature attack, so the label names its weapon.
func _on_auto_aim_changed(enabled: bool, weapon_name_key: StringName) -> void:
	_aim_label.text = tr(&"UI_AUTO_AIM_ON" if enabled else &"UI_AUTO_AIM_OFF").format({"weapon": tr(weapon_name_key)})
