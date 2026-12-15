# Changelog

All notable changes to Roguelike das Eras, for players. The game follows
[Semantic Versioning](https://semver.org/): `0.x.y` until release.

## [0.2.0] - 2026-12-15

### Added

- **Zenith**, a new Technology weapon: a beam of energy from the sky
  locks onto a random enemy on screen, aiming where it is heading. After a
  short warning on the ground it burns like a blowtorch for 2 seconds,
  spraying sparks; every enemy inside the glowing area takes damage until
  the beam goes out. At level 6 the area is much larger and the beam strikes
  almost without pause.

## [0.1.0] - 2026-12-15

The first prototype: survive the hordes of two eras and travel between them
through a portal.

### Added

- **Kaya, the Huntress**, the first playable character, with free movement in
  eight directions on an isometric field.
- **Two eras:** the Stone Age, with packs of Wolves, and the Technology Age,
  with swarms of Microbots. Enemies keep coming from outside the screen and
  chase you.
- **Era portal:** after a few minutes a portal opens and an arrow at the edge
  of the screen points to it. Step in to travel to the next era, or get dragged
  in when time runs out. A time wave sweeps the old era away and you arrive to
  a short calm.
- **Weapons that attack on their own:**
  - **Spear** (Stone): Kaya's signature weapon, a quick thrust through a line
    of enemies. It is the only attack you aim: with the mouse, or automatically
    at the closest enemy (toggle with Q).
  - **Sling** (Stone): hurls stones at the closest enemy that ricochet to the
    next one.
  - **Laser** (Technology): a lightning beam that burns through every enemy in
    a line, with sparks jumping toward nearby enemies.
- **Passives:** Thick Skin (more health), Brute Force (more damage), Boots
  (more speed) and Battery (shorter weapon cooldowns).
- **Experience and level up:** enemies drop XP gems; each level lets you pick
  one of three upgrades, up to level 6 for each weapon.
- **Combat feedback:** hit flashes, knockback, pixel particles, death
  animations, optional damage numbers and screen shake.
- **Game over:** when Kaya falls, press R to start a new run.
- Every text is ready for translation; English is the only language for now.
