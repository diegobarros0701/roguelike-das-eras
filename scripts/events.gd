extends Node
## Global signal bus (autoload "Events"). Systems that are far apart in the
## scene tree talk through these signals instead of referencing each other.
## The signals are emitted by other classes, never here.
@warning_ignore_start("unused_signal")

## The player's health changed.
signal player_health_changed(current: int, maximum: int)
## The player's health reached zero.
signal player_died
## Auto aim was turned on or off.
signal auto_aim_changed(enabled: bool, weapon_name_key: StringName)
## Debug: invulnerability toggled.
signal player_god_mode_changed(enabled: bool)
## The number of active enemies changed.
signal enemy_count_changed(count: int)
## An enemy died at a world position (used later to drop XP).
signal enemy_killed(at: Vector2, data: EnemyData)
## A weapon was added or changed level.
signal weapon_changed(name_key: StringName, level: int)
## A passive was added or changed level.
signal passive_changed(name_key: StringName, level: int)
## The player picked up XP gems worth `amount`.
signal xp_collected(amount: int)
## XP or character level changed.
signal experience_changed(current: int, required: int, level: int)
## Asks the camera to shake; `amount` (0..1) adds up and fades quickly.
## Scaled by GameSettings.screen_shake (0 = off).
signal screen_shake(amount: float)
## Freezes the game for a moment (seconds): for rare, heavy events.
signal hit_stop(duration: float)
## A player option in GameSettings changed.
signal settings_changed
## The run entered a new era (also emitted once when the run starts).
signal era_changed(era: EraData)
## A portal to the next era opened at `at`; enemies can't enter
## `protection_radius`; `colors` are the destination era's portal colors.
signal portal_opened(at: Vector2, protection_radius: float, colors: PackedColorArray)
## The portal closed (the player went through it).
signal portal_closed
## Seconds left before the portal pulls the player in (sent while it is open;
## negative when the countdown is over).
signal portal_countdown(seconds_left: float)
## The run finished arriving in `era` (end of the transition, or the start of
## the run): the HUD takes the era's accent color and, when `announce` is on,
## shows the era's title. Also the hook for switching the music.
signal era_arrived(era: EraData, announce: bool)
## The temporal wave grew to `radius` around `center`: the new era's floor
## shows inside it and the enemies it touches dissolve.
signal temporal_wave(center: Vector2, radius: float)
## The temporal wave covered the screen; enemies it didn't reach (off screen)
## are removed.
signal temporal_wave_finished
## While on, no new enemies spawn (the transition and the calm after it).
signal spawning_paused(paused: bool)
## Full-screen flash that fades out in steps over `duration` real seconds.
signal screen_flash(color: Color, duration: float)
## Asks for a sound by id (e.g. &"portal_swallow"). Nothing plays them yet:
## the audio player that listens here will come with the sound files, with a
## limit on how many play at once.
signal sound_requested(id: StringName, at: Vector2)
## The current era is collapsing: packs come `spawn_interval_scale` times as
## often apart (1 = normal, e.g. 0.5 = twice as many packs).
signal collapse_changed(spawn_interval_scale: float)
