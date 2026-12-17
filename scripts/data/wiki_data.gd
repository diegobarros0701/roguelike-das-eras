class_name WikiData
extends Resource
## The in-game wiki: rule articles plus the item catalog (Codex).
## Builds the final text of an article, filling its placeholders with values
## read from the same data the game uses, so the wiki never goes out of date.

## Placeholder pattern left behind when a fact is missing.
const PLACEHOLDER_PATTERN: String = "\\{[a-z_0-9]+\\}"
## Translation key of each mouse button's name, for key placeholders.
const MOUSE_BUTTON_KEYS: Dictionary[MouseButton, StringName] = {
	MOUSE_BUTTON_LEFT: &"INPUT_MOUSE_LEFT",
	MOUSE_BUTTON_RIGHT: &"INPUT_MOUSE_RIGHT",
	MOUSE_BUTTON_MIDDLE: &"INPUT_MOUSE_MIDDLE",
}

@export var articles: Array[WikiArticle] = []
## Every item in the game: the wiki's item pages are built from it.
@export var codex: Codex

@export_group("Sources of numbers")
@export var leveling: LevelingData
@export var character: CharacterData
## The run: the portal numbers come from its PortalRules.
@export var run: RunData


func find(article_id: StringName) -> WikiArticle:
	for article: WikiArticle in articles:
		if article.id == article_id:
			return article
	return null


## Articles of a category, in display order.
func articles_in(category: WikiArticle.Category) -> Array[WikiArticle]:
	var result: Array[WikiArticle] = articles.filter(
		func(article: WikiArticle) -> bool: return article.category == category)
	result.sort_custom(func(a: WikiArticle, b: WikiArticle) -> bool: return a.order < b.order)
	return result


func title(article: WikiArticle) -> String:
	return tr(article.title_key)


func body(article: WikiArticle) -> String:
	return tr(article.body_key).format(facts())


## Values for the article placeholders. Add a line here for each new
## placeholder; WikiData.validate() reports placeholders without a value.
func facts() -> Dictionary[String, String]:
	return {
		"xp_base": str(leveling.xp_base),
		"xp_growth": str(leveling.xp_growth),
		"choices": str(leveling.choices),
		"weapon_slots": str(leveling.weapon_slots),
		"passive_slots": str(leveling.passive_slots),
		"gem_limit": str(leveling.gem_limit),
		"pickup_radius": str(roundi(character.pickup_radius)),
		"auto_aim_range": str(roundi(character.auto_aim_range)),
		"key_auto_aim": input_name(&"toggle_auto_aim"),
		"key_aim_mouse": input_name(&"aim_with_mouse"),
		"signature_weapon": tr(character.starting_weapon.name_key) if character.starting_weapon != null else "",
		"hurt_invulnerability": str(character.hurt_invulnerability),
		"portal_minutes": str(snappedf(_portal_rules().open_after / 60.0, 0.1)),
		"portal_deadline": str(roundi(_portal_rules().deadline)),
		"calm_seconds": str(roundi(_portal_rules().calm_time)),
	}


## Portal rules of the run (defaults when there are none, so the facts still
## have values).
func _portal_rules() -> PortalRules:
	if run == null or run.portal == null:
		return PortalRules.new()
	return run.portal


## Name of the first key or button bound to an input action, as the player
## sees it (follows remapping and keyboard layout).
func input_name(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "?"
	for event: InputEvent in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		if key != null:
			if key.physical_keycode == KEY_NONE:
				return OS.get_keycode_string(key.keycode)
			# The headless display server (command line runs) has no keyboard layout.
			if DisplayServer.get_name() == "headless":
				return OS.get_keycode_string(key.physical_keycode)
			return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode))
		var mouse: InputEventMouseButton = event as InputEventMouseButton
		if mouse != null and MOUSE_BUTTON_KEYS.has(mouse.button_index):
			return tr(MOUSE_BUTTON_KEYS[mouse.button_index])
	return "?"


## Problems in the wiki (broken links, missing texts or values); empty when
## all is fine. Checked when the game starts in debug builds.
func validate() -> PackedStringArray:
	var problems: PackedStringArray = codex.validate()
	var placeholder: RegEx = RegEx.create_from_string(PLACEHOLDER_PATTERN)
	var ids: Dictionary[StringName, bool] = {}
	for article: WikiArticle in articles:
		if article.id.is_empty() or ids.has(article.id):
			problems.append("Wiki: missing or repeated id in %s" % article.resource_path)
		ids[article.id] = true
		for key: StringName in [article.title_key, article.body_key]:
			if tr(key) == String(key):
				problems.append("Wiki: '%s' has no text for %s" % [article.id, key])
		var leftover: RegExMatch = placeholder.search(body(article))
		if leftover != null:
			problems.append("Wiki: '%s' uses %s, which has no value in WikiData.facts()" % [article.id, leftover.get_string()])
	for article: WikiArticle in articles:
		for link: StringName in article.related:
			if not ids.has(link):
				problems.append("Wiki: '%s' links to missing article '%s'" % [article.id, link])
	return problems
