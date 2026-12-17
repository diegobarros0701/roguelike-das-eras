class_name DeathEffect
extends Resource
## How an enemy type dies. The enemy stops counting at once (no damage, no
## hits, out of the spatial grid); this only plays the visual, about 0.3 to
## 0.5 s in total: fall (or a PixelLab death animation, see EnemyData), a few
## blinks, then the body bursts into pixel particles with a dust cloud.
## Rare deaths (elites, bosses) use a stronger effect: bigger burst, a short
## screen shake and a tiny pause.

@export_group("Fall (drawn by code)")
## Seconds to tip over, away from the hit.
@export var fall_time: float = 0.22
## How far the sprite turns while falling (degrees).
@export var fall_degrees: float = 30.0
## How far it slides along the hit (px).
@export var fall_slide: float = 7.5
## Scale at the end of the fall (flatter: x up, y down).
@export var fall_squash: Vector2 = Vector2(1.12, 0.72)

@export_group("Blink")
@export var blink_time: float = 0.14
@export var blink_interval: float = 0.04
@export var blink_color: Color = Color(3.0, 3.0, 3.0)

@export_group("Burst")
## Height above the feet where the body bursts (px).
@export var burst_height: float = 12.5
## Pieces in the enemy's colors.
@export var burst: ParticleBurst
@export var dust: ParticleBurst

@export_group("Rare deaths")
## Screen shake when the death starts (0 = none). For elites and bosses.
@export_range(0.0, 1.0) var screen_shake: float = 0.0
## Game pause when the death starts, in seconds (0 = none). For elites and bosses.
@export var hit_stop: float = 0.0


func total_time() -> float:
	return fall_time + blink_time
