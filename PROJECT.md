# My Asteroids Game
- Engine: Godot 4.6 (Forward Plus), 2D top-down, GDScript
- My experience: advanced in web development (TypeScript, PHP, SQL); beginner in game development
- Repo: https://github.com/disstoic/asteroids-godot
- Last reviewed: 2026-12-20. Milestones 4 and 5 and animation topic steps 4-5 checked from the uploaded `player.gd`, `player.tscn`, `asteroid.gd` and `asteroid.tscn` (not yet on GitHub; the `animations` branch at `85791b8` has the sandbox work only)

## Legend
How we talk to each other in this file. Edit it freely; at each review Claude reads your marks and comments, checks the code, and updates the file.

**Status** (the box at the start of an item):

| Mark | Meaning | What to add |
|---|---|---|
| `[ ]` | To do | |
| `[~]` | Partly done | A comment saying what is left |
| `[x]` | Done | |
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
1. Change the status mark in place; don't delete items. Claude moves finished topics to **Completed** at review time.
2. "Done when:" lines describe the test for a milestone. They're plain text, not boxes.
3. Claude only marks `[x]` after reading the code (and running it when possible). If I couldn't check, the comment says so.
4. Your earlier marks were converted: `[y]`, `[+]` and `*` became `[x]`.

## Controls
- Move: W A S D
- Shoot (blaster): K
- Rockets: U (alternates between the left and right launcher)

## Structure (current)
| Path | Role |
|---|---|
| `main/` | Game start/restart, asteroid spawning |
| `player/` | `Area2D` ship, emits `hit`; owns three `Weapon` nodes |
| `weapons/weapon.*` | `Weapon` (`Node2D`): cooldown timer, spawns its projectile at its own position |
| `weapons/projectiles/` | `Projectile` base class (`projectile.gd`), base scene, `blaster`, `piercing_shot` (unused), `rocket_base` |
| `weapons/aoe/` | `rocket_explosion` (`RocketExplosion`): area damage and push |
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
- Blaster on K; two rocket launchers on U, alternating
- `Weapon`: per-weapon cooldown (all three use the default 1.0 s; `player.tscn` doesn't override it)
- `Projectile` base class with `hit_body()` and `after_hit()` hooks; blaster uses it as is, piercing shot overrides `after_hit()`, rocket overrides `hit_body()`
- Asteroid health (`max_health = 2`): knocked back if it survives, destroyed otherwise
- Rocket spawns an explosion that pushes asteroids away from its center (damage is currently 0, see Known problems)
- Timed asteroid spawning (asteroids play `move`)
- Ship thrust animation driven by a state enum: `idle`, `ramp_up`, `full`, ramp down on release
- Asteroid hit flash (`Tween`) and a one-shot destroy animation; a dying asteroid can't be hit again or hurt the player
- Getting hit restarts the round

## Design decisions
- The projectile sends damage and impulse; the asteroid decides how to react
- Weapon (when and where to shoot) is separate from projectile (how it moves and what it hits)
- Asteroids remaining after a restart is expected

## Known problems
- [x] (bug) Old bullet errors on hit
  - me: removed weapon scene entirely
  - claude: confirmed; `weapon.tscn` is now the shooter node
- [x] (bug) Asteroid screen notifier offset
  - me: fixed position to 0,0
  - claude: confirmed in `asteroid.tscn`
- [ ] (bug) Spawn path covers 1152x648 of a 2304x1296 window
  - me: no idea how to dynamically update path
  - claude: still true in the latest run (spawn positions 8..1152 by 8..648). See "Spawn along the screen edges"
  - claude: checked again at `915282f`: unchanged
- [ ] (bug) Spawn direction is overwritten by a random angle, so all asteroids head rightward
  - claude: still true; 200 test spawns all had headings between -45 and 45 degrees, whichever edge they spawned on
  - claude: checked again: 200 spawns, headings -45 to 45 degrees
- [x] Signal connections with no matching function (weapon, asteroid, blaster scenes)
  - me: removed/disconnected
  - claude: confirmed; every connection left in the scenes has a matching function
- [x] `player.gd` always fired the blaster
  - me: removed commented line
  - claude: it now uses the `Weapon` nodes
- [~] (bug) Rocket's `blast_radius` (10) and `ammo` are never used
  - claude: the explosion always has its own defaults (radius 400, damage 50, knockback 20). Pass the values from the rocket, or remove the unused ones
  - claude: radius and damage are now passed and `ammo` is used, but see the three new rocket and ammo bugs above
- [x] (bug) Explosion pushes everything to the right
  - claude: it uses its own `global_transform.x`. In a test with asteroids on all four sides, every one got velocity (20, 0). Push away from the blast's center instead
  - claude: confirmed fixed: asteroids on all four sides were pushed straight outward
- [x] (bug) Rocket still draws the red projectile dot on top of its sprite
  - claude: `rocket_default.gd` overrides `_draw()` with `pass`, but the base class connects the `draw` signal to `_on_draw`. A test confirmed the signal still fires
  - claude: confirmed in code: `_on_draw()` is now overridden with `pass`
- [ ] (bug) Explosion is effectively invisible
  - claude: it draws one circle and is freed right after the first overlap check, about 1-2 physics frames. Fixed by the explosion animation topic below
- [x] (bug) `piercing_shot` is never removed by a hit if `pierce_count` starts at 0 or below
  - claude: `after_hit()` checks `== 0` after subtracting 1; use `<= 0`
  - claude: confirmed: now `<= 0`
- [ ] (bug) Rockets deal no damage
  - claude: `blast_damage` defaults to 0.0 in `rocket_base.gd` and `rocket_base.tscn` doesn't set it, so it replaces the explosion's 50. In a test both asteroids kept health 2. Set it in the Inspector or change the default
- [ ] (bug) Weapon fires without limit once ammo runs out
  - claude: `if is_on_cooldown() and ammo > 0: return` lets every call through when `ammo <= 0`. With `ammo = 1`, 10 instant calls spawned 10 shots and left -9. Return if on cooldown **or** out of ammo
- [ ] (bug) Rocket's `knockback` isn't passed to the explosion
  - claude: the explosion uses its own 400; the rocket's value (100) has no effect

## Cleanup
- [x] `.DS_Store` files
  - me: added to `.gitignore`
  - claude: 4 are still tracked (`art/`, `art/enemies/`, `art/enemies/asteroids/`, `art/player/`). Run `git rm --cached` on each
  - me: ran git rm --cached on the files mentioned.
  - claude: confirmed: none tracked
- [x] Duplicate asteroid art in `art/enemies/`
  - me: removed *.import
  - claude: the pushed repo still has the 3 PNGs and their `.import` files. They are byte-identical to the ones in `asteroid_generic/` and nothing references them (checked by path and by UID). Delete them in the FileSystem dock
  - me: Removed the arteoid art outside `asteroid_generic/`
  - claude: confirmed. `asteroid_destroyed.png` is now used by the asteroid scene (destroy animation); `asteroid_idle.png` and `asteroid_moving.png` aren't referenced by any scene yet
- [x] `knockback` as integer
  - me: fixed
  - claude: `knockback := 100.0`
- [x] `score` is declared but never used (`main.gd`)
  - claude: removed
- [x] `"moveing"` typo in `player.gd`
- [~] `EnemyTimer` wait time (0.5 in the scene) is overridden by `ENEMY_SPAWN_TIME` (2.0)
  - me: not sure how to fix that. reset the wait time to default 1.0.
  - claude: still two sources: the code starts it with 2.0. Either call `$EnemyTimer.start()` with no argument and set Wait Time to 2.0 in the Inspector (delete the variable), or keep an `@export var` and treat the scene value as unused
- [x] `print($CooldownTimer.time_left)` in `weapon.gd` is left from debugging
  - claude: confirmed removed
- [x] Leftover template comments (`# Replace with function body.`) in `projectile.gd`, `explosion_aoe.gd`
  - claude: confirmed in those two files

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
- [x] (naming) `class_name Explosion_aoe` should be `PascalCase`, e.g. `ExplosionAoe` or just `Explosion`
  - claude: confirmed: `RocketExplosion`
- [x] (naming) `onCooldown()` should be `is_on_cooldown()` (functions are `snake_case`, booleans read as questions)
  - claude: confirmed
- [ ] (naming) `PLAYER` (an `@export` variable in `main.gd`) should be `player_scene`; `ENEMY_SPAWN_TIME` is a variable, so make it a `const` or an `@export var enemy_spawn_time`
- [~] (naming) Root nodes are lowercase in scenes (`player`, `weapon`, `blaster`, `asteroid`, `explosion_aoe`, `rocket_default`...) while others are `PascalCase` (`MainWeapon`, `EnemyTimer`). Use `PascalCase` for all node names; files stay `snake_case`
  - claude: `RocketBase` is done; `player`, `weapon`, `blaster`, `asteroid`, `explosion_aoe`, `piercing_shot`, `projectile_base` remain
- [ ] (naming) `projectile.gd` and `projectile_base.tscn` don't match. Rename the scene to `projectile.tscn` (in the editor)
- [x] (naming) `state` holds strings (`"idle"`, `"moveing"`). Use an `enum State { IDLE, MOVING }`
  - claude: `player.gd` now has `enum state { IDLE, RAMPING, FULL }`. Enum names are `PascalCase`, so `State` would match the guide
- [ ] (naming) `move_distance` in `player.gd` is a direction step of 1, not a distance. Remove it or rename it
- [ ] (naming) Order in `projectile.gd` is `extends` then `class_name`, with a trailing space; `weapon.gd` has them the other way round. Use `class_name`, then `extends`
- [ ] (naming) Art files mix schemes: `player_thrust_1` (starts at 1), `idle_00` (starts at 0, two digits), `projectile_rocket_dart_64.svg` (type, name, variant, size). Pick one pattern such as `<thing>_<state>_<frame>`
- [ ] (naming) Long callback names such as `_on_visible_on_screen_notifier_2d_screen_exited`. Fine when the editor makes them; for ones you connect in code, shorter names like `_on_screen_exited` read better
- [ ] (style) Missing type hints: `var health`, `var score`, `var player`, `var screen_size`, `speed = 600`, `var velocity = Vector2.ZERO;` (also drop the semicolon)
- [ ] (style) `player.connect("hit", _on_player_hit)` should be `player.hit.connect(_on_player_hit)`: the editor can then catch typos
- [x] (style) Unused parameter `body` in `rocket_default.gd`'s `hit_body()`. Name it `_body`
  - claude: now `_body`

## Project structure review
- [x] (structure) `weapons/` lives inside `player/`, but projectiles and explosions aren't player-only (a mine, or an exploding asteroid, would reuse them). Move it to the top level
  - claude: confirmed moved to the top level; the project imports and runs headless in Godot 4.6
- [ ] (structure) `aoe/` is an abbreviation that doesn't match the class. Use `explosions/`
- [ ] (structure) `player.gd` calls weapons by node name (`$MainWeapon`, `$LeftRocketLauncher`), so adding a weapon means editing `player.gd`. This is what keeps the "new weapon without changing other code" goal open
- [ ] (structure) `art/` is organized differently from the code folders (`art/player/weapons/projectiles/` today). Make it mirror the code folders after the move
- [ ] (structure) `piercing_shot` isn't fired by any weapon yet; use it in a `Weapon` or remove it for now
- [x] (structure) Tracked `.DS_Store` files and unreferenced duplicate art (see Cleanup)
  - claude: done, see Cleanup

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

## Completed
- [x] `Area2D` projectile as a separate scene and script
- [x] Asteroid hitbox and sprite centered
- [x] Projectiles no longer detect each other
- [x] Old bullet is removed after hitting something without `take_damage`
- [x] Health and knockback
- [x] `Projectile` base class, blaster extends it, piercing variant, base projectile scene
- [x] Weapon scene with cooldown; rocket launchers as a second weapon
- [x] Milestone 1, projectile inheritance: all `Area2D` shots share movement and damage code
- [x] Milestone 4, asteroid destroy animation: a non-looping `destroy` animation built from the `asteroid_destroyed.png` sheet (12 frames, 14 FPS, about 0.86 s); `_ready()` no longer picks animations at random (it always plays `move`), so `destroy` can't start by accident; on a lethal hit `is_dying` is set, the shape is disabled with `set_deferred`, the body is frozen with `set_deferred("freeze", true)`, and the asteroid is freed from `animation_finished`
  - claude: tested on the real scene with blaster shots: three shots in the same frame start the animation once, a shot during the animation passes through, the player touching a dying asteroid does not trigger `hit` (it does for a living one), and all 12 frames play before the node is freed. Small leftovers: a hit flash still running at the moment of death carries its tint into the first frames (kill the tween and reset `modulate` in `kill_asteroid()` if you don't like it), and the scene's default animation is still `destroy` (set it to `move`)

## Next milestones
Suggested order: the rocket damage and ammo bugs, quick fixes and naming, then the animation topic, then the three animations, then asteroid types. The animation topic first means you pick the right tool for each animation.

### 2. Different weapon types
- [~] Separate weapon (fire rate, pattern) from projectile (movement, hit)
  - claude: `Weapon` handles cooldown and spawning; no firing patterns yet
- [x] Single-shot weapon with a cooldown
- [x] Second weapon
  - me: rocket launcher (not a spread shot)
- [-] Switch weapons with a key
  - me: won't implement
- [?] Do you still want a spread shot (or burst) as a firing pattern? It would finish the separation above
  - claude: still open
- [ ] (structure) Player doesn't need to know weapon names (see Project structure review)
- Done when: a new weapon can be added without changing movement or projectile code

### 3. Different asteroid types
- [ ] Base asteroid with exported health, speed range and knockback resistance
- [ ] At least 3 variants (for example small/fast, normal, large/tough) as inherited scenes
- [ ] Spawner picks from a list, with different chances
- Done when: a new variant can be added in the editor without changing spawn logic
  - claude: `max_health` is already exported; speed range and knockback resistance aren't

### 5. Fix the ship animation
- [x] (art) Frames have different canvas sizes, so the centered sprite shifts between frames
  - claude: the new ship frames (`ship_idle_00`, `ship_thrust_00..03`) share one canvas (720x440 for the right-facing set). I measured the nose and wing pixels in all five: they are identical, and only the flame tip changes length. The ship SVGs weren't among the files you sent, so I measured the right-facing set from `ship_right.zip`; the up-facing copies in the repo's `art/toolbox_art/` are also one canvas (440x720)
  - claude: 4 different sizes (idle and thrust_4: 434x724; thrust_1: 395x675; thrust_2: 406x705; thrust_3: 400x706). Measured at the 40 alpha cutoff, the nose moves about 18 px up and down and the body about 17 px sideways between frames (half that on screen, since the sprite is scaled 0.5)
  - claude: fix by re-exporting all frames on one canvas with the ship in the same place, or by setting a per-frame offset (see the animation topic)
- [x] (bug) Animation logic: `move` is a non-looping animation that plays about 1.2 s and holds its last frame; `stop()` snaps back to the first frame instantly; `max_speed` is never played
  - claude: in a test, `stop()` reset the sprite to frame 0. Decide what you want: ramp up, loop at full speed, ramp down
  - claude: now `idle`, `ramp_up` (3 frames, 12 FPS, no loop), `full` (loop). Simulated key presses: hold gives `ramp_up` for 0.25 s then `full`; release plays `ramp_up` backwards for 0.25 s then `idle`; a quick tap and pressing again during the ramp-down both work, with no restarts
  - claude: your comment in `set_state` is fair: `idle` is started from the signal handler while the other states start in `set_state`. A tested alternative: add a `RAMP_DOWN` state and let the handler only change state (`RAMP_UP` to `FULL`, `RAMP_DOWN` to `IDLE`), so `set_state` is the only place that calls `play()`. It behaves identically. Optional
- [x] (naming) Replace the `state` strings with an enum (see Naming)
- [?] The ship doesn't turn when moving sideways or down, and the flame always points down. Keep it fixed (simple) or turn it toward the movement? Turning also affects the muzzles and weapons
- Done when: no jump between frames, thrust starts and stops smoothly, and the hitbox and weapon positions are unaffected
  - claude: all met, with the question above still open. Compared with commit `915282f`, the muzzles are within 8 px of where they were on screen (main weapon 3 px, launchers 5 to 8 px) and still fire straight up; the hitbox is 248x196 against 240x192, same orientation. The scene now has the ship facing right in local space with the root rotated -90 degrees, so the weapons have rotation 0. Move this milestone to Completed after you answer the `[?]` item

### 6. Rocket explosion
- [~] (bug) Pass `blast_radius` (and damage, knockback) from the rocket to the explosion; decide what to do with `ammo`
  - claude: see the earlier chat about blast initialization (typed variable with defaults, then a settings resource when there are more variants)
  - claude: radius and damage passed; damage value is 0 and knockback isn't passed
- [x] (bug) Push away from the explosion's center
  - claude: confirmed
- [x] (bug) Remove the red dot from the rocket
- [ ] (art) Explosion animation that scales to the blast radius
- [ ] Explosion damages once, at the start; the node is freed when the animation finishes (`animation_finished`), not right after the overlap check
- [~] (naming) Rename `Explosion_aoe` and its folder
  - claude: class and files renamed; the folder is still `aoe/`
- Done when: the rocket's radius setting changes both damage area and visuals, asteroids are pushed outward, and the effect is visible for its whole animation

### 7. Animation toolbox (learning topic)
Step-by-step plan with questions and hints: `animation_toolbox_plan.md`. Practice art: `art/toolbox/` (copy from `toolbox_art.zip`).

- [ ] (learn) Compare the three tools by building one tiny example with each: `AnimatedSprite2D` (frame by frame), `AnimationPlayer` (any property over time, plus calling methods), `Tween` (code, one-shot effects)
- [ ] (learn) Sprite sheet vs separate frames: importing, pivot and offset, why frame size matters (ties to the ship problem)
- [ ] (learn) One-shot animations: `animation_finished`, `animation_looped`, then freeing the node (ties to asteroid and explosion)
- [x] (learn) Choosing animations from state: start an animation only when it changes (`if animation != name`), not every frame
  - claude: tested in Godot 4.6 with simulated key presses (hold, release, tap, press again during the ramp-down). Hold gives `ramp_up` for 0.25 s, then `full`; release plays `ramp_up` backwards for 0.25 s, then `idle`; no restarts. Three fixes were needed in `player.gd`/`player.tscn`: connect `animation_finished`, remove the `if not player_state` check (`IDLE` is 0, so it replayed `idle` every frame), and call `set_state(RAMPING)` only from `IDLE`. I checked the state and frame sequence, not the look on screen
- [x] (learn) Small exercise: flash an asteroid with a `Tween` on `modulate` when it survives a hit
  - claude: `flash_on_damage()` in `asteroid.gd` tested on the real scene: one hit, two hits 0.05 s apart, ten hits in a row and a killing hit during a flash all end on `Color.WHITE`, with no errors. The tween is on the node, stored and killed before a new one starts. Polish: 0.5 s up and 0.5 s down is slow (the peak comes half a second after the hit); try about 0.05 s up and 0.2 s down. Kill the tween when the `destroyed` animation starts (milestone 4)
- Done when: you can pick the right tool for an effect and explain why
  - claude: steps 1-5 of `animation_toolbox_plan.md` are done. Step 6 (apply to the game): asteroid destroy and ship thrust are in the real game; the rocket explosion is next. Steps 1-3 above are still unmarked, so tick or comment them when you are ready

### 8. Spawn along the screen edges (learning topic)
- [ ] (learn) Read the viewport size in code (`get_viewport_rect().size`) instead of a hand-drawn path
- [ ] (learn) Pick a random edge and position; aim the asteroid inward with an angle range
- [ ] Remove the `Path2D` or rebuild it from the viewport size
- Done when: asteroids appear only at the window's edges and head into the screen

### 9. Naming and structure cleanup
- [ ] Work through "Naming conventions" and "Project structure review" above, a few items per commit
- Done when: no item left there, and the project opens with no warnings in the editor

## Planned ideas (later)
- More enemy types, skills, inventory
- Health bar and score HUD

## Art style
- Sprites in `art/`
- Proposed: top-down cartoon vector, flat fills, dark outline `#1c1824`, light from top left (style sheet in `animation_toolbox_plan.md`)
