# My Asteroids Game
- Engine: Godot 4.6 (Forward Plus), 2D top-down, GDScript
- My experience: advanced in web development (TypeScript, PHP, SQL); beginner in game development
- Repo: https://github.com/disstoic/asteroids-godot
- Last reviewed: 2027-01-01 at `a275bca` (`refactor-weapon` branch, chapters 2 and 9). Finished items removed; open work only
## Legend
How we talk to each other in this file. Edit it freely; at each review Claude reads your marks and comments, checks the code, and updates the file.

**Status** (the box at the start of an item):

| Mark | Meaning | What to add |
|---|---|---|
| `[ ]` | To do | |
| `[~]` | Partly done | A comment saying what is left |
| `[x]` | Done | |
| `[a]` | To be tested | |
| `[-]` | Won't do | A comment saying why |
| `[?]` | Question or needs discussion | Your question; Claude answers in a comment |

**Comments:** put them in a nested bullet under the item. Start with `me:` for yours and `claude:` for mine. Keep each to a line or two; for a longer discussion use the chat and leave a one-line summary here.

```
- [~] (bug) Spawn path covers half the window
  - me: no idea how to update the path from code
  - claude: see "Spawn along the screen edges" below
```

**Tags** (optional, after the box): `(bug)`, `(learn)`, `(naming)`, `(structure)`, `(art)`, `(feature)`, `(cleanup)`.

**Rules**
1. Change the status mark in place; don't delete items. At review time Claude removes finished (`[x]`) items and chapters.
2. "Done when:" lines describe the test for a milestone. They're plain text, not boxes.
3. Claude only marks `[x]` after reading the code (and running it when possible). If I couldn't check, the comment says so.
4. Your earlier marks were converted: `[y]`, `[+]` and `*` became `[x]`.

## Controls
- Move: W A S D
- Main weapon: K
- Main weapon select: 1 blaster, 2 scatter gun
- Rockets: U (alternates between the left and right launcher)

## Structure (current)
| Path | Role |
|---|---|
| `main/` | Game start/restart, asteroid spawning |
| `player/` | `Area2D` ship, emits `hit`; owns `PrimarySlot` and `SecondarySlot`, which hold the weapons |
| `weapon_slot.gd` (project root) | `WeaponSlot`: fires the selected child, or alternates between children |
| `weapons/weapons/` | `Weapon` base (cooldown, ammo, spawning), `blaster_gun`, `scatter_gun` (`SpreadShot`), `rocket_launcher.gd` |
| `weapons/projectiles/` | `Projectile` base class (`projectile_base.gd`), base scene, `blaster`, `piercing_shot` (unused), `rocket_base` |
| `weapons/explosions/` | `rocket_explosion` (`RocketExplosion`): area damage and push |
| `enemies/` | `RigidBody2D` asteroid with health and knockback |
| `art/` | Player, asteroid and rocket art |

## Physics layers
| Object | On layer | Detects (mask) |
|---|---|---|
| Player | 1 player | player, world, enemy |
| Asteroid | 3 enemy | player, world, weapon |
| Projectiles | 4 weapon | world, enemy |
| Explosion | none | enemy |

## Working
- 8-direction movement (600 px/s), kept inside the screen
- Blaster or scatter gun (4 shots) on K, selected with 1 and 2; two rocket launchers on U, alternating
- `Weapon`: per-weapon cooldown (all four use the default 0.2 s) and ammo (99)
- `Projectile` base class with `hit_body()` and `after_hit()` hooks; blaster uses it as is, piercing shot overrides `after_hit()`, rocket overrides `hit_body()`
- Asteroid health (`max_health = 2`): knocked back if it survives, destroyed otherwise
- Rocket spawns an animated explosion (8 frames plus a shockwave ring) that damages once and pushes asteroids away from its center; it is freed when the animation ends
- Hit spark (`Tween` on scale and alpha) on blaster and piercing shots; the rocket skips it
- Rocket blast damage is 20 now (`blast_damage` default in `rocket_base.gd`)
- Timed asteroid spawning (asteroids play `move`)
- Ship thrust animation driven by a state enum: `idle`, `ramp_up`, `full`, ramp down on release
- Asteroid hit flash (`Tween`) and a one-shot destroy animation; a dying asteroid can't be hit again or hurt the player
- Getting hit restarts the round

## Design decisions
- The projectile sends damage and impulse; the asteroid decides how to react
- Weapon (when and where to shoot) is separate from projectile (how it moves and what it hits)
- Asteroids remaining after a restart is expected

## Known problems
- [ ] (bug) Spawn path covers 1152x648 of a 2304x1296 window
  - me: no idea how to dynamically update path
  - claude: still true in the latest run (spawn positions 8..1152 by 8..648). See "Spawn along the screen edges"
  - claude: checked again at `915282f`: unchanged
- [ ] (bug) Spawn direction is overwritten by a random angle, so all asteroids head rightward
  - claude: still true; 200 test spawns all had headings between -45 and 45 degrees, whichever edge they spawned on
  - claude: checked again: 200 spawns, headings -45 to 45 degrees
- [x] (bug) Weapon fires without limit once ammo runs out
  - claude: `if is_on_cooldown() and ammo > 0: return` lets every call through when `ammo <= 0`. With `ammo = 1`, 10 instant calls spawned 10 shots and left -9. Return if on cooldown **or** out of ammo
  - claude: verified at `a275bca`: with `ammo = 1`, 3 tries fired 1 shot. Scatter volleys have their own item in chapter 2
- [ ] (bug) Rocket's `knockback` isn't passed to the explosion
  - claude: the explosion uses its own 400; the rocket's value (100) has no effect

## Cleanup
- [~] `EnemyTimer` wait time (0.5 in the scene) is overridden by `ENEMY_SPAWN_TIME` (2.0)
  - me: not sure how to fix that. reset the wait time to default 1.0.
  - claude: still two sources: the code starts it with 2.0. Either call `$EnemyTimer.start()` with no argument and set Wait Time to 2.0 in the Inspector (delete the variable), or keep an `@export var` and treat the scene value as unused

## Naming conventions
Godot's [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) is the reference. I couldn't load the page body when writing this, so the table below is from my knowledge of it; check it against the guide.

| What | Convention | Example |
|---|---|---|
| Files and folders | `snake_case` | `explosion_aoe.gd`, `piercing_shot.tscn` |
| `class_name` | `PascalCase` | `Projectile`, `Weapon` |
| Node names in scenes | `PascalCase` | `MainWeapon`, `EnemyTimer` |
| Functions, variables, signals | `snake_case` (signals in past tense) | `take_damage`, `hit` |
| Constants and enum values | `CONSTANT_CASE` | `MAX_SPEED` |
| Booleans | read as a yes/no question | `is_on_cooldown`, `has_ammo` |
| Private members | leading underscore | `_on_body_entered` |
| Code order | `class_name`, `extends`, signals, enums, constants, `@export`, variables, `@onready`, built-in functions (`_ready`...), public functions, private functions | |

Issues in the project:
- [ ] (naming) `PLAYER` (an `@export` variable in `main.gd`) should be `player_scene`; `ENEMY_SPAWN_TIME` is a variable, so make it a `const` or an `@export var enemy_spawn_time`
  - claude: unchanged in `main.gd`
- [~] (naming) Root nodes are lowercase in scenes (`player`, `weapon`, `blaster`, `asteroid`, `explosion_aoe`, `rocket_default`...) while others are `PascalCase` (`MainWeapon`, `EnemyTimer`). Use `PascalCase` for all node names; files stay `snake_case`
  - claude: `RocketBase` is done; `player`, `weapon`, `blaster`, `asteroid`, `explosion_aoe`, `piercing_shot`, `projectile_base` remain
  - claude: not done for those listed; the `blaster_gun` and `scatter_gun` roots are also `weapon`
- [x] (naming) `projectile.gd` and `projectile_base.tscn` don't match. Rename the scene to `projectile.tscn` (in the editor)
  - claude: names match as `projectile_base.*`; the project loads headless without errors
- [?] (naming) `move_distance` in `player.gd` is a direction step of 1, not a distance. Remove it or rename it
  - me: explain
  - claude: it's added to `velocity` only to set a direction; `normalized() * speed` then discards its size, so changing 1 to 5 does nothing. `speed` is what controls distance. Use `1` directly, or look up `Input.get_vector()`
- [~] (naming) Order in `projectile.gd` is `extends` then `class_name`, with a trailing space; `weapon.gd` has them the other way round. Use `class_name`, then `extends`
  - claude: fixed in `projectile_base.gd`, but the new `scatter_gun.gd` and `rocket_launcher.gd` put `extends` first
- [ ] (naming) Art files mix schemes: `player_thrust_1` (starts at 1), `idle_00` (starts at 0, two digits), `projectile_rocket_dart_64.svg` (type, name, variant, size). Pick one pattern such as `<thing>_<state>_<frame>`
  - claude: unchanged
- [x] (naming) Long callback names such as `_on_visible_on_screen_notifier_2d_screen_exited`. Fine when the editor makes them; for ones you connect in code, shorter names like `_on_screen_exited` read better
  - claude: `projectile_base.gd` now uses `_on_screen_exited`; the other long names are editor connections
- [ ] (style) Missing type hints: `var health`, `var score`, `var player`, `var screen_size`, `speed = 600`, `var velocity = Vector2.ZERO;` (also drop the semicolon)
  - claude: unchanged; `number_of_projectiles` and `spread_angle` are new untyped ones
- [ ] (style) `player.connect("hit", _on_player_hit)` should be `player.hit.connect(_on_player_hit)`: the editor can then catch typos
  - claude: unchanged
- [ ] (naming) `scatter_gun.gd` declares `class_name SpreadShot`
  - claude: match them, e.g. `ScatterGun`

## Project structure review
- [x] (structure) `player.gd` calls weapons by node name (`$MainWeapon`, `$LeftRocketLauncher`), so adding a weapon means editing `player.gd`. This is what keeps the "new weapon without changing other code" goal open
  - claude: fixed with `WeaponSlot`; no weapon names left in `player.gd`
- [ ] (structure) `art/` is organized differently from the code folders (`art/player/weapons/projectiles/` today). Make it mirror the code folders after the move
  - claude: unchanged
- [ ] (structure) `piercing_shot` isn't fired by any weapon yet; use it in a `Weapon` or remove it for now
  - claude: still not fired by any weapon
- [ ] (structure) `weapon_slot.gd` is in the project root, while weapons are in `weapons/weapons/`
  - claude: the layout below would put both directly in `weapons/`
- [ ] (structure) There is no `rocket_launcher.tscn`; `player.tscn` swaps the script on two `weapon.tscn` instances
  - claude: a scene would let you add, `equip()` or unlock a launcher like the other weapons
- [ ] (cleanup) Unused: `main_weapon_scene` and `equip_weapon()` in `player.gd`, `weapons/weapons/weapon_slot.tscn`

Suggested layout (not a rule, a target):

```
res://
├── main/                 game flow, spawning
├── player/               player.tscn / .gd
├── enemies/              asteroid.tscn / .gd (later: asteroids/ with variants)
├── weapons/
│   ├── weapon.tscn / .gd
│   ├── projectiles/      projectile.*, blaster.*, piercing_shot.*, rocket.*
│   └── explosions/       explosion.tscn / .gd
├── art/                  mirrors the folders above
└── (later) audio/, ui/
```

Do every move in Godot's **FileSystem** dock so scenes and `.import` files follow. Commit the moves on their own, without other changes, so Git can show them as renames.

## Next milestones
Suggested order: the ammo bug and rocket knockback, then asteroid types, then the spawn topic, then cleanup. Animation polish can wait (see Planned ideas).

### 2. Different weapon types
- [x] Separate weapon (fire rate, pattern) from projectile (movement, hit)
  - claude: `ScatterGun` adds a firing pattern and uses the same blaster projectile
- [a] Switch weapons with a key
  - me: won't implement
  - claude: you built this on `refactor-weapon` (keys 1 and 2, tested); change the mark if you want it tracked
- [?] Do you still want a spread shot (or burst) as a firing pattern? It would finish the separation above
  - claude: built as `ScatterGun`: 4 shots at -67.5, -22.5, 22.5, 67.5 degrees
- [x] (structure) Player doesn't need to know weapon names (see Project structure review)
  - claude: `player.gd` only uses the two slots
- Done when: a new weapon can be added without changing movement or projectile code
  - claude: met: `ScatterGun` needed no movement or projectile code. A third key still needs an input action and a line in `player.gd`
- [a] (bug) `swap_weapon()` accepts an index equal to the child count (`weapon_slot.gd:31`)
  - claude: `swap_weapon(2)` with 2 weapons, then fire, is a script error. With one weapon, key 2 would do it. Check the comparison
- [a] (bug) A scatter volley can take ammo below zero (`scatter_gun.gd`)
  - claude: with `ammo = 1` it fired 4 shots and left -3. Decide the cost per volley and check it before the loop
- [-] (bug) An empty left launcher blocks the right one (`weapon_slot.gd:16`)
  - claude: the index only moves after a shot. Only matters once the launchers' ammo can differ
- [-] (feature) Export the scatter gun's projectile count and fan width
  - claude: the fan is fixed by `180 / count`, so 4 shots span 135 degrees

### 3. Different asteroid types
- [ ] Base asteroid with exported health, speed range and knockback resistance
- [ ] At least 3 variants (for example small/fast, normal, large/tough) as inherited scenes
- [ ] Spawner picks from a list, with different chances
- Done when: a new variant can be added in the editor without changing spawn logic
  - claude: `max_health` is already exported; speed range and knockback resistance aren't

### 5. Ship movement
- [?] The ship doesn't turn when moving sideways or down, and the flame always points down. Keep it fixed (simple) or turn it toward the movement? Turning also affects the muzzles and weapons
  - claude: the scene has the ship facing right in local space with the root rotated -90 degrees, so turning is a rotation of the root (or of the sprite only, if the weapons should keep firing up). Answer here and I'll turn it into steps
- Done when: the ship moves the way you decided and the muzzles, hitbox and thrust animation still line up

### 6. Rocket explosion
- [~] (bug) Pass knockback from the rocket to the explosion
  - claude: radius and damage are passed (verified); knockback isn't: add `@export var blast_knockback` to `rocket_base.gd` and set `explosion.knockback` in `explode()`
  - claude: later, when there are more rocket variants, a settings resource can replace the separate exports
- Done when: the rocket's radius setting changes both damage area and visuals, asteroids are pushed outward, and the effect is visible for its whole animation
  - claude: all met; only the knockback item above is left, then remove this chapter

### 8. Spawn along the screen edges (learning topic)
- [ ] (learn) Read the viewport size in code (`get_viewport_rect().size`) instead of a hand-drawn path
- [ ] (learn) Pick a random edge and position; aim the asteroid inward with an angle range
- [ ] Remove the `Path2D` or rebuild it from the viewport size
- Done when: asteroids appear only at the window's edges and head into the screen

### 9. Naming and structure cleanup
- [~] Work through "Naming conventions" and "Project structure review" above, a few items per commit
  - claude: started: 3 items done, the rest listed above
- Done when: no item left there, and the project opens with no warnings in the editor
  - claude: not met: items remain. No errors on headless load; I couldn't check the editor's warnings panel

## Planned ideas (later)
Animation polish (from the toolbox topic; each is small and independent, and each practices one tool):
- [ ] (learn) Ship flame as its own sprite (`ship_hull` + `flame` from `ship_right.zip`), tween `scale.y` with thrust; this replaces the thrust frames and makes a `RAMP_DOWN` state unnecessary
- [ ] (learn) Optional refactor of `player.gd`: add a `RAMP_DOWN` state so the signal handler only changes state and `set_state()` is the only place that calls `play()`
- [ ] (learn) Screen shake on a rocket explosion: add a `Camera2D`, `Tween` its `offset`, then kill and restart the tween on a second explosion
- [ ] (learn) Muzzle flash in `Weapon.shoot()` so every weapon gets it (an effect scene exported on the weapon, same pattern as `hit_spark_scene`)
- [ ] Random rotation and `speed_scale` on asteroids so identical ones look different
- [ ] Rocket hit spark: call `spawn_spark()` from `RocketBase.hit_body()` or leave it out on purpose
- [ ] Spark size from damage (`START_SCALE` times a factor) so a rocket and a blaster shot differ
- [ ] A dedicated `Effects` node for spawned effects (explosions, sparks) instead of `get_parent()`; then restarting the round can clear them
- [ ] (learn) Challenge from the topic: destroy effect that combines frames and a `Tween` fade; free the node on whichever finishes last
- [ ] (learn) `GPUParticles2D` for asteroid debris
- [ ] (learn) `AnimationTree` once a node has many states (blend ship thrust and turning, if you decide the ship should turn)
- [ ] Audio: play sounds from `AnimationPlayer` call-method or audio tracks (explosion, thrust loop)

Other ideas:
- More enemy types, skills, inventory
- Health bar and score HUD
- Tip for any new art: import SVGs at a larger scale (Import dock, `svg/scale`) if they look soft when scaled up

## Art style
- Sprites in `art/`
- Top-down cartoon vector, flat fills with one shade tone, dark outline `#1c1824`, light from the top left; linear filtering
- Palette: hull `#f8f9fc` / `#d5dae4`, accent `#ee3b3b`, glass and flame blues, rock browns `#8d7766` / `#ab927c`, fire `#e0431f` to `#ff8a24` to `#ffd23f`
- Practice art lives in `art/toolbox_art/`. Pivot is the frame center except the right-facing `flame` (pivot at its right edge)

| Asset | Frame size | Frames | FPS / loop |
|---|---|---|---|
| `ship_*` (right-facing) | 720x440 | idle 1, thrust 4 | 10 |
| `flame` | 176x96 | 1 | tween |
| `asteroid_idle`, `asteroid_cracked` | 192x192 | 1 each | - |
| `asteroid_destroyed_00..07` + sheet (4x2) | 192x192 | 8 | 14, no loop |
| `explosion_00..07` + sheet (4x2) | 256x256 | 8 | 16, no loop (largest radius 126.5 px) |
| `shockwave_ring`, `spark` | 256x256, 64x64 | 1 each | `Tween` |
