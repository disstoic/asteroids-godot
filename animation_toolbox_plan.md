# Learning plan: Animation toolbox (milestone 7)

Godot 4.6, GDScript. Total: about 6-8 hours, in 6 short sessions.
Try each step before opening its hint.

**Setup:** copy `toolbox_art/` to `res://art/toolbox/`. Build the experiments in a new `sandbox/` folder, one scene per tool, and run each with **Run Current Scene** (F6). Your game stays untouched until step 6.

## The three tools at a glance
| Tool | Think of it as (web) | Good for | Weak at |
|---|---|---|---|
| `AnimatedSprite2D` + `SpriteFrames` | a GIF with named states | drawn frames: flame, explosion | anything that isn't swapping textures |
| `AnimationPlayer` | CSS `@keyframes` with a timeline editor | several properties and nodes in sync, method calls at exact times | values only known at runtime |
| `Tween` | the Web Animations API, or a JS tween library | short code-driven effects with runtime values | long, hand-tuned sequences |

The analogies are only a starting point; step 1 is where you find the differences.

## Step 1. Same effect, three ways (1.5 h)
Make `asteroid_idle.svg` pulse (scale 1.0 → 1.2 → 1.0), or for frames, play `explosion_00..07`.
1. `AnimatedSprite2D`: the explosion from separate frames.
2. `AnimationPlayer`: keyframe `scale` on a `Sprite2D`, and add a **Call Method** track that prints at the peak.
3. `Tween`: the same pulse in about three lines.

**Questions**
- Which one could you change without opening the editor? Which one without touching code?
  - me attempt1: Tween can be changed without openiing editor, animatedsprite2d and AnimationPlayer change without touchinng code. 
- If the pulse size depended on the damage taken, which tool fits?
  - me: If pulse size depended on damage tween would be the best option.
- What happens to each if you trigger it again halfway through?
  - me: AnimationPLayer and animatedSpride2d continues the animation, tween queues up and does the animation twice, 

<details><summary>Hint: Tween</summary>

`create_tween()`, then two `tween_property(sprite, "scale", target, seconds)` calls. Steps run one after another unless you say otherwise. Look up `set_trans` and `set_ease`.
</details>
<details><summary>Hint: restarting a Tween</summary>

Keep it in a variable. Before making a new one, `if tween: tween.kill()`, and reset the property, or the effects fight or drift.
</details>

**Done when:** all three run, and you wrote one line for each on when you'd use it.

## Step 2. Sheet vs separate frames, pivot and size (1 h)
1. Build the explosion again from `explosion_sheet.svg` (**Add frames from sprite sheet**, 4 columns x 2 rows).
2. Make an animation with your current `player_idle.png` and `player_thrust_1.png`; watch the jump. Then do the same with `ship_idle_00.svg` and `ship_thrust_00.svg` (both 440x720).
3. Try `centered` and `offset` on the sprite.

**Questions**
- With `centered` on, what point of each texture lands on the node's position?
  - the center
- Why does a 395x675 frame next to a 434x724 one move the ship?
  - because the size between frames does not match event if the ship has the same size the background is not the same.
- Your repo already has `asteroid_idle.png`, `asteroid_moving.png` and `asteroid_destroyed.png` sheets that no scene uses. Keep sheets or `frames/`? Why not both?
  - Depends on the usage I assume. Sheets seem much faster to set up while framed offer more flexybility

<details><summary>Hint: sheet grid</summary>

Frame size = sheet size / grid. `explosion_sheet` is 1024x512, so each frame is 256x256. `asteroid_destroyed.png` is 768x576 with 192x192 frames: work out the grid.
</details>
<details><summary>Hint: SVG looks blurry when enlarged</summary>

Godot turns SVG into a bitmap at import. Raise **Scale** in the Import dock and reimport; don't stretch the node a lot.
</details>

**Done when:** you can explain the ship jump in one sentence.

## Step 3. One-shot animations (1 h)
In the sandbox, play `asteroid_destroyed_00..07` once, then free the node.

**Questions**
- Connect both `animation_finished` and `animation_looped`. Which fires with Loop on? With Loop off?
  - `animation_looped` fires with loop on, `animation_finished` fires with loop off.
- What happens if you free the node right after calling `play()`? (Your rocket explosion does something close to this.)
  - The animation dissapears, not sure if it even has time to start.
- `AnimationPlayer` also has `animation_finished`. What is different about its arguments?
  - `AnimaitnoPlayer` has the animation name argument. assuming which animation has finished, is case multiple animations play at the same time using one player.

<details><summary>Hint</summary>

Turn **Loop** off in `SpriteFrames`, then `animation_finished.connect(queue_free)` before `play("destroyed")`.
</details>

**Done when:** the node disappears from the **Remote** scene tree after the last frame.

## Step 4. Choose animation from state (1 h)
Sandbox ship with `idle` (1 frame), `ramp_up` (`thrust_00..02`, no loop), `full` (`thrust_02`, `thrust_03`, loop).

**Questions**
- What does `play("full")` do when `full` is already playing? And `play("ramp_up")` every frame after it has finished?
  - Nothingm the animation continues from when it was left. `ramp_up` restarts if played after it finished.
  - claude: correct (checked in Godot 4.6)
- Who should start `full`: `_process`, or the end of `ramp_up`?
  - End of ramp_up
  - claude: correct. While `full` loops, `animation_finished` never fires; `animation_looped` does
- What if the key is released halfway through `ramp_up`?
  - ramp_up should play in reverse from where it left of.
  - claude: correct. Pressing again halfway through the reverse continues forward from the same frame

<details><summary>Hint: shape of the code</summary>

`enum State { IDLE, RAMP_UP, FULL }` and one `set_state(new_state)` that returns early if nothing changes, and is the only place that calls `play()`.
</details>
<details><summary>Hint: ramp down</summary>

Look up `play_backwards()`.
</details>

**Done when:** tapping and holding the key both look right, with no restarts or stuck frames.

**Review (claude, 2026-12-20): done.** Tested the real `player.gd` and `player.tscn` with simulated key presses: hold, release, tap and pressing again during the ramp-down all behave correctly (`ramp_up` 0.25 s, then `full`; ramp-down 0.25 s, then `idle`). Fixes it needed: connect `animation_finished` in the scene, initialize `player_state` instead of `if not player_state` (`IDLE` is 0), and only call `set_state(RAMPING)` from `IDLE`. Not checked visually.

## Step 5. Tween exercise: flash on hit (30 min)
In the real asteroid: flash when it survives a hit.

**Questions**
- Should you tween the `RigidBody2D` or its `AnimatedSprite2D`?
- `modulate` multiplies the texture colour. What will tweening to `Color.WHITE` show?
- Two hits arrive quickly. What colour does the asteroid end on?

<details><summary>Hint</summary>

Call a `flash()` function from the surviving branch of `take_damage`. Go to a tint such as red, or a value above 1 such as `Color(3, 3, 3)`, then back to `Color.WHITE`. Kill the previous tween first.
</details>

Note: your rockets currently do 0 damage (see PROJECT.md), so they make a handy test for the flash until you fix that.

**Done when:** every surviving hit flashes and the colour always returns to normal.

**Review (claude, 2026-12-20): done.** `flash_on_damage()` tweens the `AnimatedSprite2D` (the answer to the first question), stores the tween, kills the old one and uses `create_tween()` on the node. Tested: single hit, two hits 0.05 s apart, ten quick hits and a killing hit during a flash all end on `Color.WHITE`, with no errors. A tween on a freed node stops within two frames. Polish: try 0.05 s up and 0.2 s down so each hit reads as its own flash. The other two questions are still open in this file.

## Step 6. Apply it (2 h, leads into milestones 4-6)
Pick the asteroid destroy animation first.

| Effect | Suggested tool | Assets |
|---|---|---|
| Asteroid destroyed | `AnimatedSprite2D`, one-shot | `asteroid_destroyed_*` (or your existing frames) |
| Ship thrust | `AnimatedSprite2D` + state | `ship_*`, or `ship_hull` + `flame` as two sprites |
| Rocket explosion | frames, plus a `Tween` on a ring | `explosion_*`, `shockwave_ring` |
| Hit spark | `Tween` on scale and alpha | `spark` |

**Traps to think about**
- During the destroy animation, can the asteroid still hurt the player, absorb shots, or take a second explosion?
- Why must collision be disabled with `set_deferred`?
- `_ready()` picks a random animation from all of them. What happens once `destroyed` exists?
- The explosion art fills a 240 px circle at its largest. What scale matches `radius`?

<details><summary>Hint: scale</summary>

`scale = Vector2.ONE * (radius * 2.0 / 240.0)`. Apply it to the sprite only, not the `Area2D` whose shape already uses `radius`.
</details>

## Possible improvements (after the milestone)
- Ship: keep the flame as its own sprite and tween its `scale.y` with thrust.
- Rocket explosion: add a small screen shake with a `Tween` on a `Camera2D` offset (you'd need to add the camera).
- Muzzle flash on `Weapon.shoot()`, so every weapon gets it.
- Random rotation and playback speed on asteroids, so identical ones look different.
- Later: `GPUParticles2D` for debris, and `AnimationTree` once states multiply.

## Final check (answer without looking)
1. A door that opens, plays a sound at frame 10 and then disables its collision: which tool?
  a: Animation player
2. A health bar sliding to a new value: which tool?
   a: tween
3. A walking cycle drawn as 8 images: which tool?
  a: animated sprite or animation player.
4. Why doesn't `animation_finished` fire for your asteroid's `idle`?
  a: It's on loop

**Challenge:** make the destroy effect combine two tools, frames for the break-up and a `Tween` that fades it out. Which signal do you free the node on?

## Progress summary (paste into later chats)
- Done: movement, blaster, alternating rockets, weapon cooldown, projectile inheritance, asteroid health and knockback
- Animation toolbox (milestone 7): steps 1-5 done (three tools compared, sheets vs frames, one-shot animations, ship thrust states in the real player, `Tween` hit flash on asteroids); step 6 (apply to the game) in progress: asteroid destroy animation and ship thrust are in the real game
- Next: rocket explosion animation (scaled to the blast radius, freed when it finishes), then the open bugs in `PROJECT.md` (rocket damage 0, unlimited ammo)

## Art style sheet (for the new assets)
Top-down 2D, cartoon vector, flat fills with one shade tone, dark outline `#1c1824`, light from the top left. Hull `#f8f9fc` / `#d5dae4`, accent `#ee3b3b`, glass and flame blues, rock browns `#8d7766` / `#ab927c`, fire `#e0431f` → `#ff8a24` → `#ffd23f`.

| Asset | Frame size | Frames | Suggested FPS / loop |
|---|---|---|---|
| `ship_idle_00` | 440x720 | 1 | - |
| `ship_thrust_00..03` | 440x720 | 4 | 10; see step 4 |
| `ship_hull`, `flame` | 440x720, 96x176 | 1 each | layered version; pivot the flame at its top edge |
| `asteroid_idle`, `asteroid_cracked` | 192x192 | 1 each | - |
| `asteroid_destroyed_00..07`, `_sheet` (4x2) | 192x192 | 8 | 14, no loop |
| `explosion_00..07`, `_sheet` (4x2) | 256x256 | 8 | 16, no loop |
| `shockwave_ring`, `spark` | 256x256, 64x64 | 1 each | animate with a Tween |

Right-facing versions (`ship_right.zip`): the ship files are 720x440, `flame` is 176x96 with its pivot at the right edge, and `ship_thrust_sheet` is 2160x880 (3 columns, 2 rows). The ship thrust is already in the real player (step 4 review).

Pivot is the frame center except for `flame`. The ship uses about the same footprint as your current art, so try it at scale 0.5 and check the muzzle positions. Use linear filtering (the default).
