class_name CrowdRules
extends Resource
## How the horde spreads out (used by the EnemyManager). Each enemy keeps a
## personal space (EnemyData.crowd_radius, a 2:1 ellipse on the ground) apart
## from its body (body_radius: damage, contact, weapons). An enemy whose way
## toward the player is taken slows down and goes around instead of pushing,
## so the horde forms layers around the player instead of squeezing.

@export_group("Separation")
## How strongly enemies inside each other's personal space push apart (1/s).
@export var separation_strength: float = 8.0
## At most this many neighbors are considered per enemy and update.
@export var max_neighbors: int = 8
## Separation (and blocking) is recomputed for 1 in N enemies per tick (the
## others reuse their last value), to spread the cost.
@export var separation_update_stride: int = 2
## Top speed of the push apart (px/s), so enemies spawned on top of each
## other spread out instead of flying off. 0 = no limit.
@export var max_push_speed: float = 120.0

@export_group("Blocked")
## A neighbor inside the personal space blocks the way when it is within this
## angle (degrees) of the direction to the player, on either side.
@export_range(0.0, 90.0) var blocked_cone_degrees: float = 60.0
## Share of the chase speed kept by a blocked enemy.
@export_range(0.0, 1.0) var blocked_speed_scale: float = 0.15
## Speed of the step to the side of a blocked enemy going around, as a share
## of its chase speed. It goes to the side with fewer neighbors in the way.
@export_range(0.0, 1.0) var sidestep_speed_scale: float = 0.6
