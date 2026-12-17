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
@export var offset: Vector2 = Vector2(300.0, 165.0)
## Radius (px) around the portal that enemies can't enter.
@export var protection_radius: float = 80.0
## Seconds the player has to go through the portal; when they run out, the
## portal takes the player by force from wherever they are ("Tether").
@export var deadline: float = 60.0
## The player walks into the portal when their feet are this close to the
## portal's feet (px; 24 = the ring's half width, 16, plus the player's feet,
## 8).
@export var swallow_distance: float = 30.0

@export_group("Indicator")
## While the portal is open and off screen, an arrow at the screen edge points
## to it (HUD, PortalIndicator), in the destination era's portal colors, drawn
## in game pixels. Distance from the screen edges (px; the top one clears the
## HUD bars and the countdown).
@export var indicator_margin: float = 12.0
@export var indicator_top_margin: float = 45.0
## Arrow length and half width (px).
@export var indicator_length: float = 18.0
@export var indicator_half_width: float = 12.0
## Seconds per pulse at the start of the deadline (x) and at its end (y): it
## pulses faster as time runs out. On each pulse it brightens and nudges this
## many px toward the portal, then settles back in steps.
@export var indicator_pulse_interval: Vector2 = Vector2(1.2, 0.2)
@export var indicator_pulse_nudge: int = 2
## How much whiter the arrow gets at the peak of a pulse (0..1), and its
## outline color.
@export_range(0.0, 1.0) var indicator_pulse_brighten: float = 0.6
@export var indicator_outline: Color = Color(0.04, 0.04, 0.07, 1.0)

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
@export var crack_length: int = 11
## Seconds until a crack fades.
@export var crack_lifetime: float = 3.0

@export_group("Transition")
## Game speed during the transition (0.3 = 30%), from the moment the portal
## swallows the player until the arrival.
@export var slow_motion_scale: float = 0.3
## Seconds (real time) the portal takes to close after the cut, when the
## player walked in, and of the temporal wave.
@export var rupture_time: float = 0.1
@export var wave_time: float = 1.3
## Full-screen flash when the portal closes over the player, and how long it
## takes to fade (real seconds).
@export var flash_color: Color = Color(1.0, 1.0, 1.0, 0.75)
@export var flash_time: float = 0.15
## How far past the screen corners the wave goes (px).
@export var wave_margin: float = 60.0
## Particles along the wave front: points per emission and seconds between them.
@export var wave_front_points: int = 6
@export var wave_front_interval: float = 0.04
## Seconds after the arrival until the player can move and be hurt again.
@export var arrival_time: float = 0.5
## Seconds without new enemies after the arrival.
@export var calm_time: float = 4.0

@export_group("Flicker")
## Walking into the portal on their own: the player stands still and their
## silhouette jumps between the colors of the eras, faster and faster, like a
## TV channel being changed; then a hard cut (gone from one frame to the next)
## and a flash, and the portal closes (rupture_time). Times are real seconds.
## (Taken by force when the deadline runs out: "Tether" below.)
@export var flicker_time: float = 0.6
## Seconds between two color changes: at the start (x) and at the end (y).
@export var flicker_interval: Vector2 = Vector2(0.14, 0.02)
## How the changes speed up (1 = steadily, higher = later and faster).
@export var flicker_ease: float = 1.5
## Most pixels the body shifts sideways on each change (1 or 2).
@export var flicker_shift: int = 2
## One palette per era, darkest to brightest: each pixel takes the shade that
## matches its brightness. Stone/earth, ember/orange, metal/blue-grey,
## neon/cyan-magenta.
@export var flicker_palettes: Array[PackedColorArray] = [
	PackedColorArray([Color(0.23, 0.17, 0.12), Color(0.45, 0.34, 0.22), Color(0.66, 0.53, 0.36), Color(0.85, 0.76, 0.6)]),
	PackedColorArray([Color(0.3, 0.08, 0.04), Color(0.65, 0.2, 0.05), Color(0.95, 0.45, 0.1), Color(1.0, 0.8, 0.35)]),
	PackedColorArray([Color(0.16, 0.19, 0.24), Color(0.33, 0.38, 0.46), Color(0.55, 0.62, 0.7), Color(0.8, 0.86, 0.92)]),
	PackedColorArray([Color(0.12, 0.05, 0.2), Color(0.85, 0.2, 0.75), Color(0.3, 0.9, 1.0), Color(0.9, 1.0, 1.0)]),
]

@export_group("Tether")
## Taken by force (the deadline ran out with the player away from the
## portal): a thread of energy catches them and reels them in, with the same
## flicker and palettes. Real seconds from the swallow until they are inside
## the portal (the cut), and of those the last ones: the pull.
@export var tether_entry_time: float = 1.7
@export var tether_zip_time: float = 0.15
## Seconds between two color changes while tethered: at the start (x) and
## at the end (y), just before the pull.
@export var tether_flicker_interval: Vector2 = Vector2(0.25, 0.02)
## Camera (it only slides, no zoom): when the thread catches the player it
## glides to a point between them and the portal so both are on screen (when
## they don't fit, as close as it can while the player stays this many px
## inside the screen edges); during the pull it follows the player into the
## portal, quicker; after the cut it settles back on the player. Rates: how
## fast it closes the gap, per second (higher = quicker, snappier).
@export var tether_camera_glide_rate: float = 5.0
@export var tether_camera_follow_rate: float = 20.0
@export var tether_camera_margin: float = 72.0
## Tether: seconds the thread takes to shoot from the portal to the player
## (the colors start changing after it); its width from start to fully charged
## (px); how much whiter it gets; seconds each pulse lasts after a change; how
## much it crackles sideways (px).
@export var tether_attach_time: float = 0.15
@export var tether_width: Vector2 = Vector2(1.0, 4.0)
@export_range(0.0, 1.0) var tether_brighten: float = 0.6
@export var tether_pulse_time: float = 0.05
@export var tether_wobble: float = 1.0
## Where the thread holds the body: 0 (top of the head) to 1 (feet).
@export_range(0.0, 1.0) var tether_chest_height: float = 0.4
## Taken by force (the deadline ran out): the thread drags the player over the
## ground from the catch until inside the ring at the end of the pull; how it
## speeds up (power: 1 even, higher = slower start).
@export var tether_drag_ease: float = 2.0
## The pull into the portal lasts tether_zip_time; how it speeds up (power), and
## the streak of light it leaves (afterimages of the body, spread over at
## most this many px behind it).
@export var tether_pull_ease: float = 2.0
@export var tether_streak_images: int = 4
@export var tether_streak_length: float = 60.0
