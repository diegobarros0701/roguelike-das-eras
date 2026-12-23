class_name CharacterVisual
extends Resource
## Look of a playable character (CharacterData.visual): still sprites, one per
## direction, plus the animations that exist so far, each in its own folder.
## A direction without an animation uses the still sprite; while walking, it
## bobs by code (whole pixels, no scaling). Never mirrored to fill the gaps.

## Name of the special attack's animation in the sprite set.
const SPECIAL_ANIMATION: StringName = &"special"

## Folder with one still sprite per direction, named like the PixelLab
## directions (south.png, south-east.png...).
@export_dir var stills_folder: String = ""
## Folder with an idle loop per direction (<direction>/frame_NNN.png), for the
## directions that have one; the others use the still sprite.
@export_dir var idle_folder: String = ""
@export var idle_fps: float = 6.0
## Folder with a run loop per direction (<direction>/frame_NNN.png), for the
## directions that have one; the others use the still sprite and the bob.
@export_dir var run_folder: String = ""
@export var run_fps: float = 12.0
## Row of the canvas the feet stand on in the run frames. The run is aligned
## on this fixed ground line, not on the feet of each frame: the character is
## in the air in some of them, and the median would sink the sprite.
@export var run_ground_row: int = 78

## Folder with the reaction to the portal's pull per direction
## (<direction>/frame_NNN.png). Empty: dragged in the still pose, facing the
## portal. How it plays is in CharacterData (pull_resist_*).
@export_dir var pull_resist_folder: String = ""

@export_group("Special attack (animation test)")
## Folder with the special attack per direction (<direction>/frame_NNN.png),
## played once. Empty: this look has no special attack.
@export_dir var special_folder: String = ""
## Time of each frame, in milliseconds, in order.
@export var special_frame_ms: PackedInt32Array = PackedInt32Array()
## Row of the canvas the feet stand on in the special attack frames.
@export var special_ground_row: int = 100

@export_group("Bob (directions without a run loop)")
## How high the sprite steps up while walking (px).
@export var bob_height: int = 1
## Seconds of one step: up for the first half, down for the second.
@export var step_time: float = 0.333
