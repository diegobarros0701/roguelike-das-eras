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
@export var move_speed: float = 125.0
## Damage dealt to the player on contact.
@export var contact_damage: int = 5
## Radius of the body around the feet, in pixels: used for contact with the
## player and to keep enemies from piling on top of each other.
@export var body_radius: float = 12.5
## Personal space in the horde (px, half the width of a 2:1 ellipse on the
## ground): neighbors keep out of it. Only for spreading the horde; damage,
## contact and weapons use body_radius.
@export var crowd_radius: float = 12.5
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
## metadata.json of the enemy's PixelLab export. Empty = the enemy is drawn as
## a simple placeholder shape (see the Placeholder group) until it has sprites.
@export_file("*.json") var sprite_metadata_path: String = ""
## Which state of the export to use (index in "states" of the metadata).
@export var sprite_state_index: int = 0
## PixelLab animation used while chasing the player.
@export var move_animation: StringName = &"Running"
## Frames per second of the move animation.
@export var move_fps: float = 12.0

@export_group("Variety")
## Each enemy rolls its own animation speed when it comes out of the pool, so
## a pack doesn't run in lockstep. The sprites' palette is never changed by
## code (no tint, no scale): variety comes from animation, position and drawn
## variants.
## Animation speed: up to this share faster or slower (0.1 = +-10%).
@export_range(0.0, 0.5) var animation_speed_variation: float = 0.1

@export_group("Placeholder")
## Size in pixels of the placeholder shape (an oval body with an "eye"), used
## while the enemy has no sprites.
@export var placeholder_size: Vector2i = Vector2i(13, 10)
@export var placeholder_color: Color = Color(0.55, 0.58, 0.64)
## Color of the eye and the outline accent.
@export var placeholder_accent: Color = Color(0.25, 0.9, 1.0)


## Sprites of this enemy: its PixelLab export, or a placeholder shape.
func sprite_set() -> PixelLabSpriteSet:
	if sprite_metadata_path.is_empty():
		return PixelLabSpriteSet.placeholder(resource_path, placeholder_size, placeholder_color, placeholder_accent, move_animation)
	return PixelLabSpriteSet.load_from_metadata(sprite_metadata_path, sprite_state_index)
