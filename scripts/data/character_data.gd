class_name CharacterData
extends Resource
## Tunable data of a playable character. One .tres per character in res://data/characters/.

## Translation key of the character's name (see localization/translations.csv).
@export var name_key: StringName = &""

@export_group("Movement")
## Movement speed in pixels per second.
@export var move_speed: float = 130.0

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
