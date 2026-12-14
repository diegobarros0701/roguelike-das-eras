class_name WikiArticle
extends Resource
## One wiki article explaining a rule of the game (aiming, fusion, luck...).
## One .tres per article in res://data/wiki/articles/, listed in data/wiki/wiki.tres.
## Texts live in localization/wiki.csv. Numbers and keys never go in the text:
## use placeholders like {weapon_slots}, filled from game data by WikiData.

enum Category {
	BASICS, ## How a run works: XP, levels, health.
	COMBAT, ## Weapons, aiming, damage.
	ATTRIBUTES, ## Player attributes: luck, speed...
	ITEMS, ## Item slots and how items are offered.
	FUSION, ## Fusion rules.
	ERAS, ## Eras and switching between them.
}

## Translation key of each category's name (in localization/wiki.csv).
const CATEGORY_KEYS: Dictionary[Category, StringName] = {
	Category.BASICS: &"WIKI_CATEGORY_BASICS",
	Category.COMBAT: &"WIKI_CATEGORY_COMBAT",
	Category.ATTRIBUTES: &"WIKI_CATEGORY_ATTRIBUTES",
	Category.ITEMS: &"WIKI_CATEGORY_ITEMS",
	Category.FUSION: &"WIKI_CATEGORY_FUSION",
	Category.ERAS: &"WIKI_CATEGORY_ERAS",
}

## Stable id, used for links between articles. Never change it after release.
@export var id: StringName = &""
@export var category: Category = Category.BASICS
## Position inside the category (lower comes first).
@export var order: int = 0
@export var title_key: StringName = &""
@export var body_key: StringName = &""
## Ids of articles shown as "see also".
@export var related: Array[StringName] = []
