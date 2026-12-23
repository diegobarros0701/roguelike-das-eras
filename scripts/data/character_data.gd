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
## Sprite folders and frame times of the character.
@export var visual: CharacterVisual
## Name of the animation used while standing still.
@export var idle_animation: StringName = &"Idle"
## Name of the animation used while moving.
@export var move_animation: StringName = &"Walking"
## Name of the animation of resisting the portal's thread (spear planted,
## leaning back), played facing the portal while the thread holds them. A
## visual without it (no pull_resist_folder) is dragged in its still pose.
@export var pull_resist_animation: StringName = &"Pull_resist"
@export var pull_resist_fps: float = 12.0
## Frames played once at the start (from this one), then the loop from
## pull_resist_loop_from to the last frame.
@export var pull_resist_start_frame: int = 2
@export var pull_resist_loop_from: int = 4
## When the animation lacks the direction toward the portal, it may be
## mirrored (e.g. south-east shown as south-west).
@export var pull_resist_mirror: bool = true
