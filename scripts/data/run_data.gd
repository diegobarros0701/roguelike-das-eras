class_name RunData
extends Resource
## How a run goes through the eras. In the prototype it is a fixed list
## (Stone, then Technology); once there are 3 portals to choose from, the next
## era will be drawn instead. One file: res://data/run.tres.

## Eras in the order they are visited. The run starts in the first one.
@export var eras: Array[EraData] = []
## How the player leaves an era (portal, deadline, collapse): the same for
## every era.
@export var portal: PortalRules
