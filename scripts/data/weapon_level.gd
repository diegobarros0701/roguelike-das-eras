class_name WeaponLevel
extends Resource
## Stats of a weapon at one level. Each weapon uses the fields that make sense
## for it and ignores the rest.

## Damage per hit.
@export var damage: float = 10.0
## Seconds between attacks.
@export var cooldown: float = 1.0
## How far the attack reaches, in pixels.
@export var reach: float = 56.0
## Width of the attack, in pixels (e.g. thickness of a thrust or beam).
@export var width: float = 12.0
## How many enemies one attack can hit (1 = only the first one).
@export var pierce: int = 1
