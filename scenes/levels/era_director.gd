class_name EraDirector
extends Node
## Keeps track of the current era of the run and how long the player has been
## in it. When the era changes it emits Events.era_changed; the floor, the
## enemy spawner and the level up listen to that signal, so none of them needs
## to know about the others.
##
## For now the era only changes with a debug key (a "dry" switch, without the
## portal or the transition effects, which come next).

const GROUP: StringName = &"era_director"

@export var run: RunData

## Current era (null before the run starts).
var era: EraData
## Seconds spent in the current era.
var time_in_era: float = 0.0

var _era_index: int = -1


func _ready() -> void:
	add_to_group(GROUP)
	# Deferred so every listener is ready when the first era is announced.
	_enter_era.call_deferred(0)


func _physics_process(delta: float) -> void:
	time_in_era += delta


## True when the run has an era after the current one.
func has_next_era() -> bool:
	return run != null and _era_index + 1 < run.eras.size()


## Moves on to the next era of the run, if there is one.
func advance() -> void:
	if has_next_era():
		_enter_era(_era_index + 1)


func _enter_era(index: int) -> void:
	if run == null or index < 0 or index >= run.eras.size():
		push_error("EraDirector: the run has no era %d" % index)
		return
	_era_index = index
	era = run.eras[index]
	time_in_era = 0.0
	Events.era_changed.emit(era)
