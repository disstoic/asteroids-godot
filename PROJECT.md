# My Asteroids Game
- Engine: Godot 4.6 (Forward Plus), 2D top-down, GDScript
- My experience: beginner in game development
- Repo: https://github.com/disstoic/asteroids-godot

## Controls
- Move: W A S D
- Shoot: K (one shot per press)

## Structure
| Path | Role |
|---|---|
| `main/` | Game start/restart, asteroid spawning, adds fired projectiles to the scene |
| `player/` | `Area2D` ship; emits `shoot` and `hit` |
| `player/weapons/` | `RigidBody2D` projectile, moved with `move_and_collide`, drawn as a red dot |
| `enemies/` | `RigidBody2D` asteroid |
| `art/` | Player and asteroid sprites |

## Physics layers
| Object | On layer | Detects (mask) |
|---|---|---|
| Player | 1 player | player, world, enemy |
| Asteroid | 3 enemy | player, world, weapon |
| Projectile | 4 weapon | world, enemy, weapon |

## Working
- 8-direction movement, kept inside the screen, with thrust animation
- Shooting from the `Muzzle` marker (always upward; the ship does not rotate)
- Timed asteroid spawning with a random animation
- One hit destroys an asteroid (`take_damage` ignores the damage amount)
- Getting hit restarts the round immediately

## Current goal
Second weapon type using `Area2D`, compared with the `RigidBody2D` one.
- [ * ] Build an `Area2D` projectile as a separate scene and script
- [ ] Compare both: hit detection, pushing, bullet vs bullet, high speed
- [ ] Add a shared `Projectile` base class and a piercing variant

Later: split "weapon" (fire rate, firing pattern) from "projectile" (movement, hit).

## Known problems
* Asteroid sprite, hitbox and screen notifier are offset from the scene origin (hitbox at 263,186)
* Spawn path covers 1152x648 of a 2304x1296 window and is a triangle, so asteroids can appear mid-screen
- Spawn direction is overwritten by a random angle, so all asteroids drift rightward
* Projectiles that collide with each other stay stuck and print a message every physics tick
* A projectile is only removed on hit if the target has `take_damage`
- `body_entered` is connected in `weapon.tscn` and `asteroid.tscn`, but neither script has `_on_body_entered`
- Asteroids remain after a restart - expected

## Cleanup
- `.DS_Store` files are committed - added to gitignore
- Possible duplicate asteroid art directly in `art/enemies/` (check before deleting)
- `score` is declared but unused; `"moveing"` typo; `EnemyTimer` wait time is overridden by `ENEMY_SPAWN_TIME`

## Planned ideas
- More enemy types, skills, inventory

## Art style
- Sprites in `art/`; style guide not defined yet
