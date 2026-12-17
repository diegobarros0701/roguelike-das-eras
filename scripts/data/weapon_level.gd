class_name WeaponLevel
extends Resource
## Stats of a weapon at one level. Each weapon uses the fields that make sense
## for it and ignores the rest.

## Damage per hit.
@export var damage: float = 10.0
## Seconds between attacks.
@export var cooldown: float = 1.0
## How far the attack reaches, in pixels.
@export var reach: float = 70.0
## Width of the attack, in pixels (e.g. thickness of a thrust or beam).
@export var width: float = 15.0
## How many enemies one attack can hit (1 = only the first one).
@export var pierce: int = 1
## Projectiles (or other repeated pieces) per attack.
@export var amount: int = 1
## Times a projectile jumps to another enemy after a hit (0 = no ricochet).
@export var bounces: int = 0
## Projectile speed, in pixels per second.
@export var speed: float = 375.0
## Seconds one attack lasts, for attacks that stay on (e.g. a beam); 0 = instant.
@export var duration: float = 0.0
## Seconds between hits while a lasting attack is on.
@export var hit_interval: float = 0.2
