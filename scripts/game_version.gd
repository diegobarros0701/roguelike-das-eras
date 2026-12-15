class_name GameVersion
## The game's version (Semantic Versioning, see CLAUDE.md "Versões"). The only
## source is Project Settings → Application → Config → Version; nothing else
## keeps the number by hand.


## The version number, e.g. "0.1.0".
static func number() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0.0.0"))


## The version as the player sees it, e.g. "v0.1.0".
static func label() -> String:
	return TranslationServer.translate(&"UI_VERSION").format({"version": number()})
