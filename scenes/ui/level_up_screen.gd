class_name LevelUpScreen
extends CanvasLayer
## Shows the level up options as cards and reports which one was chosen.
## Works while the game is paused (process mode "Always").
## Choose with the mouse, or with arrows/Tab + Enter, or with keys 1, 2, 3.

signal option_chosen(option: UpgradeOption)

const CARD_SIZE: Vector2 = Vector2(225, 150)
const CARD_FONT_SIZE: int = 14
const CARD_COLOR: Color = Color(0.13, 0.11, 0.09)
const CARD_BORDER: Color = Color(0.45, 0.38, 0.28)
const CARD_HIGHLIGHT: Color = Color(1.0, 0.85, 0.45)
## Ignores input for a moment after showing up, so a key already being
## pressed (e.g. while moving) doesn't pick a card by accident.
const INPUT_DELAY: float = 0.3

var _options: Array[UpgradeOption] = []
var _input_blocked_until: float = 0.0

@onready var _cards: HBoxContainer = $Center/Box/Cards


func _ready() -> void:
	hide()


func present(options: Array[UpgradeOption]) -> void:
	_options = options
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()

	var first_card: Button = null
	for index: int in options.size():
		var option: UpgradeOption = options[index]
		var card: Button = Button.new()
		card.custom_minimum_size = CARD_SIZE
		card.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_theme_font_size_override(&"font_size", CARD_FONT_SIZE)
		card.add_theme_stylebox_override(&"normal", _card_style(CARD_BORDER))
		card.add_theme_stylebox_override(&"pressed", _card_style(CARD_HIGHLIGHT))
		card.add_theme_stylebox_override(&"hover", _card_style(CARD_HIGHLIGHT))
		card.add_theme_stylebox_override(&"focus", _card_style(CARD_HIGHLIGHT))
		card.text = "%d. %s\n%s\n\n%s" % [index + 1, option.title(), option.level_text(), option.description()]
		card.pressed.connect(_choose.bind(index))
		_cards.add_child(card)
		if first_card == null:
			first_card = card

	_input_blocked_until = Time.get_ticks_msec() / 1000.0 + INPUT_DELAY
	show()
	if first_card != null:
		first_card.grab_focus()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _is_input_blocked():
		get_viewport().set_input_as_handled()
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	var index: int = key_event.physical_keycode - KEY_1
	if index >= 0 and index < _options.size():
		get_viewport().set_input_as_handled()
		_choose(index)


func _choose(index: int) -> void:
	if _is_input_blocked() or index < 0 or index >= _options.size():
		return
	option_chosen.emit(_options[index])


## Opaque card background with a 1-pixel border.
func _card_style(border: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = CARD_COLOR
	style.border_color = border
	style.set_border_width_all(2)
	style.set_content_margin_all(9)
	return style


func _is_input_blocked() -> bool:
	return Time.get_ticks_msec() / 1000.0 < _input_blocked_until
