# Thunder Wings - Project Architecture

## Folder Structure

```text
assets/
  3dmodels/
    players/
      stylized_war_plane.glb
      phoenix_90_sci-fi_vtol.glb

scenes/
  bullets/
    player/
      PlayerBasicBullet.tscn
  enemies/
    EnemyPlane.tscn
  effects/
    Explosion.tscn
  main/
    Main.tscn
  player/
    Player.tscn

scripts/
  bullets/
    bullet_base.gd
    bullet_manager.gd
  enemies/
    enemy_manager.gd
    enemy_plane.gd
  effects/
    explosion_effect.gd
  main.gd
  player_controller.gd
  speed_lines.gd
  square_clouds.gd
  islands.gd

docs/
  PROJECT.md
  ARCHITECTURE.md
  GAMEPLAY.md
```

## Main Scene

`scenes/main/Main.tscn` is the project startup scene, configured in `project.godot` with:

```text
run/main_scene="res://scenes/main/Main.tscn"
```

The scene contains these main nodes:

- `WorldEnvironment`: background and ambient light configuration.
- `DirectionalLight3D`: main light source, with shadows enabled for the plane, clouds, and islands.
- `Camera3D`: orthographic top-down camera.
- `Sea`: ocean plane with a blue material.
- `SeaHaze`: subtle translucent color layer above the ocean.
- `ReflectionProbe`: adds a light reflective feel to the water.
- `Islands`: generates procedural stylized islands.
- `SpeedLines`: generates motion streaks on the ocean surface.
- `SquareClouds`: generates procedural rounded clouds.
- `BulletManager`: owns and spawns bullet instances.
- `EnemyManager`: spawns enemy planes on an interval.
- `Player`: instance of `scenes/player/Player.tscn`.

## Player Scene

`scenes/player/Player.tscn` uses a `CharacterBody3D` root with `player_controller.gd` attached.

Main structure:

- `Player`: movement/physics root.
- `Visual`: contains the model and is used for visual banking/rotation.
- `Model`: instance of `stylized_war_plane.glb`.
- `CollisionShape3D`: simple player collision shape.

The model is scaled to game size with `Vector3(0.1, 0.1, 0.1)`.

## Scripts

### `scripts/player_controller.gd`

Controls the full player-plane behavior:

- Reads keyboard input.
- Moves the plane on the X/Z plane.
- Clamps the plane inside the camera play area.
- Keeps the plane nose pointed toward the top of the screen.
- Banks the plane when steering left/right.
- Creates a pivot for the propeller and spins it around its center.
- Fires player bullets through `BulletManager` when `Z` is held.
- Enables real shadows for the plane mesh hierarchy.

Current input is read directly from:

- `KEY_LEFT` / `KEY_A`
- `KEY_RIGHT` / `KEY_D`
- `KEY_UP` / `KEY_W`
- `KEY_DOWN` / `KEY_S`

### `scripts/main.gd`

Attached to the `Main` node. Touch controls are currently hidden, but the button creation code remains in the file and can be re-enabled later.

### `scripts/speed_lines.gd`

Generates dark-blue translucent streaks on the ocean surface. These streaks scroll downward on the screen to create a sense of speed.

### `scripts/square_clouds.gd`

Generates rounded white cloud clusters. Clouds sit between the plane and the ocean and can receive shadows from Godot lighting.

### `scripts/islands.gd`

Generates stylized cartoon/isometric islands:

- Thick sand base.
- Green grass top.
- Beach/sand paths.
- Small pond.
- Tree with trunk and leaf clusters.
- Gray rock cluster.

Each island has randomized size, shape, rotation, and position.

### `scripts/bullets/bullet_base.gd`

Base behavior for bullets:

- Stores speed, lifetime, team, and damage.
- Moves along a configured direction.
- Adds team bullets to a group such as `player_bullets`.
- Frees itself when its lifetime expires.

### `scripts/bullets/bullet_manager.gd`

Owns bullet instances and exposes spawn methods. The current player weapon uses `spawn_player_basic_bullet()`, and enemies use `spawn_enemy_red_bullet()`.

### `scripts/enemies/enemy_manager.gd`

Spawns enemy planes at the top of the screen. The current interval is `10` seconds.

### `scripts/enemies/enemy_plane.gd`

Controls enemy movement and bullet collision:

- Moves the enemy downward on the screen.
- Fires red bullets after random intervals.
- Detects `player_bullets`.
- Spawns an explosion effect when hit.
- Removes both the bullet and the enemy.

### `scripts/player_hitbox.gd`

Detects `enemy_bullets` hitting the player and calls the player destruction behavior.

### `scripts/effects/explosion_effect.gd`

Animates the explosion scale, alpha fade, and flash light.

## Rendering And Motion Flow

The camera looks downward along the Y axis. The game simulates forward flight by scrolling the environment downward:

- Speed lines scroll quickly.
- Clouds scroll at a medium speed.
- Islands scroll more slowly.

The player does not automatically advance forward; instead, the player moves inside a limited on-screen area.

## Shadow Notes

The project uses `DirectionalLight3D` for real-time shadows. Because the camera is top-down and the plane is above the clouds/ocean, shadow visibility depends on:

- The angle of `DirectionalLight3D`.
- The distance between the plane, clouds, and ocean.
- Ambient light intensity.
- Whether each material can receive shadows.

Clouds use a lit shader with alpha scissor so they remain rounded while receiving shadows more reliably than alpha-blended surfaces.
