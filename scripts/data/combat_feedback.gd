class_name CombatFeedback
extends Resource
## How combat events look: enemy hits, damage numbers, the enemy's lunge when
## it hurts the player, the player's hurt reaction and the health bar. Only visuals: nothing here changes the balance.
##
## Principle: the more often an event happens, the subtler its feedback.
## Common hits are small (flash, pop, push); rare events (the player getting
## hurt, elites dying) are strong (shake, pause).
## One file: res://data/vfx/combat_feedback.tres.

@export_group("Enemy hit")
## Above 1 brightens the sprite: light tones go white while the dark outline
## stays, so the enemy flashes white without losing its shape.
@export var hit_flash_color: Color = Color(3.0, 3.0, 3.0)
@export var hit_flash_time: float = 0.08
## Extra scale at the peak of the hit "pop" (0.1 = 10% bigger).
@export var hit_pop_scale: float = 0.1
@export var hit_pop_time: float = 0.1
## How fast a knockback push fades (1/s). Higher = shorter, snappier push;
## the distance a hit pushes comes from WeaponData.knockback.
@export var knockback_decay: float = 18.0

@export_group("Damage numbers")
## At most this many numbers on screen; new ones replace the oldest.
@export var damage_number_limit: int = 30
@export var damage_number_lifetime: float = 0.55
## How far a number rises while it lives (px).
@export var damage_number_rise: float = 15.0
## Height above the enemy's feet where numbers appear (px).
@export var damage_number_height: float = 32.5
@export var damage_number_color: Color = Color(1.0, 0.96, 0.86)
@export var damage_number_shadow: Color = Color(0.12, 0.08, 0.06)

@export_group("Enemy attack")
## The enemy that hurts the player lunges toward them by this much (px).
@export var lunge_distance: float = 7.5
@export var lunge_time: float = 0.16

@export_group("Player hurt")
@export var hurt_flash_color: Color = Color(1.0, 0.3, 0.3)
@export var hurt_flash_time: float = 0.1
## During the rest of the invulnerability the player blinks: this is the
## time between two blinks and the opacity of the faded state.
@export var hurt_blink_interval: float = 0.06
@export_range(0.0, 1.0) var hurt_blink_alpha: float = 0.3
@export_range(0.0, 1.0) var hurt_shake: float = 0.3

@export_group("Health bar")
## Seconds the lost chunk waits before draining.
@export var health_lost_delay: float = 0.35
## Drain speed of the lost chunk (fraction of the bar per second).
@export var health_lost_drain: float = 0.5
@export var health_shake_time: float = 0.25
## Largest shake offset (px).
@export var health_shake_pixels: int = 3
@export var health_fill_color: Color = Color(0.78, 0.16, 0.13)
@export var health_lost_color: Color = Color(0.98, 0.84, 0.6)
@export var health_back_color: Color = Color(0.14, 0.08, 0.07, 0.9)
@export var health_border_color: Color = Color(0.0, 0.0, 0.0)
