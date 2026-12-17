class_name ShadowStyle
extends Resource
## Look of the characters' shadows on the ground (CharacterShadows): a small
## 2:1 ellipse of dithered dark pixels under each enemy and the player, drawn
## under every character. The color's alpha makes the pixels translucent (the
## chosen look). Only visual.

## Color of the shadow's pixels.
@export var color: Color = Color(0.1, 0.12, 0.08, 0.42)
## Share of the ellipse's pixels drawn (0..1, ordered 4x4 pattern).
@export_range(0.0, 1.0) var density: float = 0.5
## Enemies: half width of the shadow, as a share of the enemy's crowd_radius
## (the height is half the width, like everything on the ground).
@export var enemy_radius_scale: float = 0.8
## Moves every shadow from the feet (px; positive y = lower on screen).
@export var offset: Vector2 = Vector2.ZERO
