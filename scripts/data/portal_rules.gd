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
## Seconds the player has to go through the portal; when they run out, the
## portal swallows the player from wherever they are.
@export var deadline: float = 60.0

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

@export_group("Transition")
## Game speed during the transition (0.3 = 30%), from the moment the portal
## swallows the player until the arrival.
@export var slow_motion_scale: float = 0.3
## Seconds (real time) of the rupture (the portal swells and closes behind a
## flash) and of the temporal wave.
@export var rupture_time: float = 0.1
@export var wave_time: float = 1.3
## How much the portal swells at the start of the rupture (0.35 = 35% bigger).
@export var portal_swell: float = 0.35
## Full-screen flash when the portal closes over the player, and how long it
## takes to fade (real seconds).
@export var flash_color: Color = Color(1.0, 1.0, 1.0, 0.75)
@export var flash_time: float = 0.15
## How far past the screen corners the wave goes (px).
@export var wave_margin: float = 48.0
## Particles along the wave front: points per emission and seconds between them.
@export var wave_front_points: int = 6
@export var wave_front_interval: float = 0.04
## Seconds after the arrival until the player can move and be hurt again.
@export var arrival_time: float = 0.5
## Seconds without new enemies after the arrival.
@export var calm_time: float = 4.0

@export_group("Swallow")
## The portal swallows the player like a cartoon vacuum ("spaghettification"),
## in one continuous motion: the body is a segment between a front tip (the
## part nearest the portal) and a back tip, both pulled into the portal's
## mouth (the ring's center) along the line player -> portal. The front tip
## gets there first and goes on inside (hidden), so the body stretches between
## the tips, thinner the longer it gets, and flows into the mouth. The image is
## never turned. Times are real seconds (the slow motion doesn't stretch them).
## The swallow starts when the player touches the portal: their feet this
## close to the portal's feet (px; 24 = the ring's half width, 16, plus the
## player's feet, 8). Or wherever the player is when the deadline runs out.
@export var swallow_distance: float = 24.0
## Seconds from the start until the back tip goes in (then the snap).
@export var swallow_time: float = 0.6
## Part of swallow_time the front tip takes to reach the mouth (0..1).
@export var front_arrival: float = 0.35
## Speed each tip reaches the mouth with, as a multiple of its average speed
## (1 = steady, 2 = speeds up into the portal, up to 3). Both start at the
## speed the player already had; a tip that would be too fast at first slows
## down (the back one holds back), which stretches the body.
@export_range(0.0, 3.0) var front_ease: float = 2.5
@export_range(0.0, 3.0) var back_ease: float = 2.5
## How much thinner the body gets near the portal than at the back, once
## stretched (0 = even width; 1 = the front half as wide as the middle).
@export_range(0.0, 1.5) var taper: float = 0.9
## Thinnest the body gets, as a part of its width (it never vanishes sideways).
@export_range(0.0, 1.0) var min_width: float = 0.12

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
## Tether: seconds the thread takes to shoot from the portal to the player
## (the colors start changing after it); its width from start to fully charged
## (px); how much whiter it gets; seconds each pulse lasts after a change; how
## much it crackles sideways (px).
@export var tether_attach_time: float = 0.15
@export var tether_width: Vector2 = Vector2(1.0, 3.0)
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
@export var tether_streak_length: float = 48.0
