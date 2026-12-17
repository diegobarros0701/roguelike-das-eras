class_name CharacterData
extends Resource
## Tunable data of a playable character. One .tres per character in res://data/characters/.

## Translation key of the character's name (see localization/translations.csv).
@export var name_key: StringName = &""

@export_group("Health")
## Maximum health points.
@export var max_health: int = 100
## Seconds of invulnerability after taking a hit.
@export var hurt_invulnerability: float = 0.5

@export_group("Movement")
## Movement speed in pixels per second.
@export var move_speed: float = 162.5
## Radius of the body around the feet, in pixels. Enemies touching it deal damage.
@export var body_radius: float = 10.0
## Half width of the character's shadow on the ground (px; see ShadowStyle).
@export var shadow_radius: float = 14.0
## XP gems closer than this (in pixels) fly to the character.
@export var pickup_radius: float = 50.0
## With auto aim on, weapons aim at the closest enemy within this distance (px).
@export var auto_aim_range: float = 480.0

@export_group("Weapons")
## Weapon the character starts the run with.
@export var starting_weapon: WeaponData

@export_group("Sprites")
## metadata.json of the character's PixelLab export.
@export_file("*.json") var sprite_metadata_path: String = ""
## Which state of the export to use (index in "states" of the metadata).
@export var sprite_state_index: int = 0
## PixelLab animation used while standing still.
@export var idle_animation: StringName = &"Idle"
## PixelLab animation used while moving (e.g. "Walking" or "Running").
@export var move_animation: StringName = &"Walking"
## Frames per second of the idle animation.
@export var idle_fps: float = 10.0
## Frames per second of the move animation.
@export var move_fps: float = 12.0
## PixelLab animation of resisting the portal's thread (spear planted,
## leaning back), played facing the portal while the thread holds them.
@export var pull_resist_animation: StringName = &"Pull_resist"
@export var pull_resist_fps: float = 12.0
## Frames played once at the start (from this one), then the loop from
## pull_resist_loop_from to the last frame.
@export var pull_resist_start_frame: int = 2
@export var pull_resist_loop_from: int = 4
## When the animation lacks the direction toward the portal, it may be
## mirrored (e.g. south-east shown as south-west).
@export var pull_resist_mirror: bool = true
