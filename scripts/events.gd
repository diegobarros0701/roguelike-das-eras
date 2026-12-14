extends Node
## Global signal bus (autoload "Events"). Systems that are far apart in the
## scene tree talk through these signals instead of referencing each other.

## The player's health changed.
signal player_health_changed(current: int, maximum: int)
## The player's health reached zero.
signal player_died
## Debug: invulnerability toggled.
signal player_god_mode_changed(enabled: bool)
## The number of active enemies changed.
signal enemy_count_changed(count: int)
## An enemy died at a world position (used later to drop XP).
signal enemy_killed(at: Vector2, data: EnemyData)
## A weapon was added or changed level.
signal weapon_changed(name_key: StringName, level: int)
