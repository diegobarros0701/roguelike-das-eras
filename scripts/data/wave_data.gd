class_name WaveData
extends Resource
## How enemies spawn over time. Enemies come in packs, just outside the screen.

## Enemy type spawned by this wave.
@export var enemy: EnemyData

@export_group("Timing")
## Seconds between packs when the wave starts.
@export var spawn_interval_start: float = 2.0
## Seconds between packs at the end of the ramp.
@export var spawn_interval_end: float = 0.5
## Seconds to go from the start interval to the end interval.
@export var ramp_duration: float = 300.0

@export_group("Packs")
## Smallest number of enemies in one pack.
@export var pack_size_min: int = 2
## Largest number of enemies in one pack.
@export var pack_size_max: int = 4
## How spread out the enemies of a pack are, in pixels.
@export var pack_spread: float = 30.0

@export_group("Limits")
## No new packs while this many enemies are alive.
@export var max_alive: int = 300
## Extra distance beyond the screen edge where packs appear, in pixels.
@export var spawn_margin: float = 60.0


## Seconds between packs after `elapsed` seconds of wave.
func interval_at(elapsed: float) -> float:
	var t: float = clampf(elapsed / ramp_duration, 0.0, 1.0) if ramp_duration > 0.0 else 1.0
	return lerpf(spawn_interval_start, spawn_interval_end, t)
