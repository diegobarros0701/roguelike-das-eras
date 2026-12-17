class_name SilhouetteStyle
extends Resource
## Look of the player's silhouette, drawn over the enemies standing in front
## of them (lower on screen, so drawn on top by the y-sort), only on the
## covered pixels: a 1 px outline and a fill, like a shadow over the enemies.
## The fill can be dithered (fill_density below 1) or solid; the colors'
## alpha makes it translucent (the chosen look: an opaque outline and a
## solid, translucent fill).

## Outline color (1 px around the sprite).
@export var outline_color: Color = Color(0.39, 0.864, 1.0)
## Color of the fill inside.
@export var fill_color: Color = Color(0.698, 1.0, 1.0, 0.541)
## Share of the inside pixels drawn (0..1, ordered 4x4 pattern; 1 = solid).
@export_range(0.0, 1.0) var fill_density: float = 1.0
## Off: the whole silhouette is drawn while someone covers the player.
## On: only the covered pixels (the screen is compared with the player's
## own pixels; costs a copy of the screen per frame while it shows).
@export var only_where_covered: bool = true

@export_group("Covered")
## An enemy covers the player when it stands lower on screen than the
## player's feet, by less than `cover_depth` px (its sprite reaches up over
## them), and less than `cover_half_width` px to either side.
@export var cover_half_width: float = 10.0
@export var cover_depth: float = 40.0
