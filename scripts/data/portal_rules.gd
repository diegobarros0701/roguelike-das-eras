class_name PortalRules
extends Resource
## Rules of leaving an era, the same for every era: when the portal opens,
## its protection zone, the deadline and how the era collapses meanwhile.
## One file: res://data/portal.tres (linked from RunData). Only the look that
## depends on the era stays in EraData (crack color, portal colors).
## Once the run has stages, numbers that change by stage will live here too.

@export_group("Portal")
## Seconds in an era before the portal to the next era opens.
@export var open_after: float = 300.0
## Where the portal opens, relative to the player: a random point on an
## ellipse of these half sizes (px), so it starts inside the view.
@export var offset: Vector2 = Vector2(200.0, 110.0)
## Radius (px) around the portal that enemies can't enter.
@export var protection_radius: float = 64.0
## Seconds the player has to go through the portal before it pulls them in.
@export var deadline: float = 60.0
## Speed (px/s) at which the portal pulls the player when the deadline ends.
@export var pull_speed: float = 260.0

@export_group("Collapse")
## While the portal is open, packs come this many times as often apart
## (0.5 = twice as many packs).
@export var spawn_interval_scale: float = 0.5
## Seconds between cracks near the screen edges: at the start and at the end
## of the deadline (it speeds up as time runs out).
@export var crack_interval: Vector2 = Vector2(0.6, 0.1)
## Screen shake per crack, at the start and at the end of the deadline. The
## camera offset grows with the square of the shake (see CameraShake): below
## about 0.6 a single crack moves the view less than one pixel.
@export var shake: Vector2 = Vector2(0.75, 0.9)
## Length of each crack branch (px).
@export var crack_length: int = 9
## Seconds until a crack fades.
@export var crack_lifetime: float = 3.0
