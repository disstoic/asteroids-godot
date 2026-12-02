# My Asteroids Game
- Engine: Godot 4.6 (Forward Plus), 2D top-down, GDScript
- My experience: beginner in game development
- Repo: https://github.com/disstoic/asteroids-godot
- Last reviewed: 2026-11-30, commit `7b29bbe`

## Controls
- Move: W A S D
- Shoot: K (one shot per press)

## Structure
| Path | Role |
|---|---|
| `main/` | Game start/restart, asteroid spawning, adds fired projectiles to the scene |
| `player/` | `Area2D` ship; emits `shoot` and `hit` |
| `player/weapons/weapon.*` | Old `RigidBody2D` projectile (not currently fired) |
| `player/weapons/projectiles/blaster.*` | `Area2D` projectile (currently fired) |
| `enemies/` | `RigidBody2D` asteroid with health and knockback |
| `art/` | Player and asteroid sprites |

## Physics layers
| Object | On layer | Detects (mask) |
|---|---|---|
| Player | 1 player | player, world, enemy |
| Asteroid | 3 enemy | player, world, weapon |
| Both projectiles | 4 weapon | world, enemy |

## Working
- 8-direction movement, kept inside the screen, with thrust animation
- Shooting from the `Muzzle` marker (always upward; the ship does not rotate)
- `Area2D` blaster: movement, hit detection, damage and knockback
- Asteroid health (`max_health = 2`): knocked back if it survives, destroyed otherwise
- Timed asteroid spawning with a random animation
- Getting hit restarts the round immediately

## Design decisions
- The projectile sends damage and impulse; the asteroid decides how to react
- Asteroids remaining after a restart is expected

## Known problems
- Old bullet errors on hit: it calls `take_damage(damage)`, but two arguments are required. It then stays against the asteroid and repeats the error - removed weapon scene entirely
- Asteroid `VisibleOnScreenNotifier2D` is still at `(266, 176)` (hitbox and sprite are fixed) - fixed position to 0,0
- Spawn path is now a rectangle, but covers 1152x648 of a 2304x1296 window - no idea how to dynamically update path
- Spawn direction is overwritten by a random angle, so all asteroids head rightward (about -45 to 45 degrees) 
- Signal connections with no matching function:
  - `weapon.tscn`: `body_entered` - removed
  - `asteroid.tscn`: `body_entered` - disconnected from scene
  - `blaster.tscn`: notifier `draw` - disconnected from scene
- `player.gd` always fires `Blaster`; the old `WEAPON` line is commented out - removed commented line.

## Cleanup
- `.DS_Store` is ignored now, but 5 files are still tracked (`git rm --cached`)
- Possible duplicate asteroid art directly in `art/enemies/` (check before deleting) - removed *.import
- `knockback` is an integer; use `100.0` to allow decimals - fixed.
- `score` is unused; `"moveing"` typo; `EnemyTimer` wait time is overridden by `ENEMY_SPAWN_TIME`

## Completed
- [x] `Area2D` projectile as a separate scene and script
- [x] Asteroid hitbox and sprite centered
- [x] Projectiles no longer detect each other
- [x] Old bullet is removed after hitting something without `take_damage`
- [x] Health and knockback

## Next milestones
Fix first: old bullet call, notifier position, spawn path and direction.

### 1. Projectile inheritance
- [x] Compare both projectiles: hit detection, pushing, high speed
- [x] `Projectile` base class (`Area2D`): speed, damage, knockback, movement, hit handling
- [x] Blaster extends `Projectile`
- [x] Piercing variant that overrides only what happens after a hit
- Done when: both `Area2D` shots work, with no copied movement or damage code
- [+] Add base projectile scene with shared collision layer, masks, variables.

### 2. Different weapon types
- [ ] Separate weapon (fire rate, pattern) from projectile (movement, hit)
- [y] Single-shot weapon with a cooldown
- [y] Second weapon, such as a spread shot - rocket launcher
- [ ] Switch weapons with a key - won't implement
- Done when: a new weapon can be added without changing movement or projectile code

### 3. Different asteroid types
- [ ] Base asteroid with exported health, speed range and knockback resistance
- [ ] At least 3 variants (for example small/fast, normal, large/tough) as inherited scenes
- [ ] Spawner picks from a list, with different chances
- Done when: a new variant can be added in the editor without changing spawn logic

### 4. Asteroid destroy animation
- [ ] Add a non-looping `destroyed` animation to `SpriteFrames` (frames already exist)
- [ ] Keep it out of the random choice made in `_ready()`
- [ ] On death: ignore further hits, disable collision (deferred), stop movement
- [ ] Remove the asteroid when `animation_finished` fires
- Done when: it plays once, cannot hit anything while playing, then disappears

## Planned ideas (later)
- More enemy types, skills, inventory

## Art style
- Sprites in `art/`; style guide not defined yet
