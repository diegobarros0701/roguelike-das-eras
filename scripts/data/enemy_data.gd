class_name EnemyData
extends Resource
## Tunable data of one enemy type. One .tres per enemy in res://data/enemies/.

## Stable id, used for links in the wiki and saved data. Never change it
## after release (the file name and the name key may change).
@export var id: StringName = &""
## Translation key of the enemy's name (see localization/translations.csv).
@export var name_key: StringName = &""
## Translation key of the wiki's flavor text (optional, in localization/wiki.csv).
@export var lore_key: StringName = &""

@export_group("Stats")
## Maximum health points (used once weapons exist).
@export var max_health: float = 10.0
## Movement speed in pixels per second.
@export var move_speed: float = 100.0
## Damage dealt to the player on contact.
@export var contact_damage: int = 5
## Radius of the body around the feet, in pixels: used for contact with the
## player and to keep enemies from piling on top of each other.
@export var body_radius: float = 10.0
## XP dropped on death.
@export var xp_value: int = 1
## 0 = takes the full knockback of hits, 1 = never pushed back.
@export_range(0.0, 1.0) var knockback_resistance: float = 0.0

@export_group("Death")
## How the death looks (fall, blinks, burst; shake and pause for rare enemies).
@export var death_effect: DeathEffect
## PixelLab animation to play instead of the fall drawn by code, when it
## exists in the export. It plays in the direction the enemy was facing; with
## only 2 or 4 directions exported, the closest one is used. Empty = fall drawn
## by code.
@export var death_animation: StringName = &""
@export var death_fps: float = 12.0

@export_group("Sprites")
## metadata.json of the enemy's PixelLab export.
@export_file("*.json") var sprite_metadata_path: String = ""
## Which state of the export to use (index in "states" of the metadata).
@export var sprite_state_index: int = 0
## PixelLab animation used while chasing the player.
@export var move_animation: StringName = &"Running"
## Frames per second of the move animation.
@export var move_fps: float = 12.0
