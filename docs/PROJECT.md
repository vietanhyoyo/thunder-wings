# Thunder Wings - Project Overview

## Overview

Thunder Wings is a 3D fighter-plane game with a top-down camera. The game is designed for a vertical mobile screen, with the current viewport set to `720x1280`.

The player controls a plane flying above the ocean. The environment below includes seawater, speed lines, clouds, stylized islands, lighting, and shadows. The current visual direction leans toward an arcade/cartoon style that remains readable on small screens.

## Current Goals

The current build focuses on the core gameplay prototype:

- Render a 3D player plane using `stylized_war_plane.glb`.
- Control the plane with arrow keys or `WASD`.
- Use a top-down camera.
- Keep the plane nose pointed toward the top of the screen.
- Bank the plane left/right when steering.
- Spin the plane propeller around its own center.
- Use ocean environment layers to create a sense of forward motion.
- Use islands, clouds, and shadows to communicate altitude and depth.
- Spawn enemy planes and let player bullets destroy them.

## Technical Foundation

- Engine: Godot 4.6.
- Physics: Jolt Physics.
- Rendering: Forward Plus.
- Main scene: `res://scenes/main/Main.tscn`.
- Player scene: `res://scenes/player/Player.tscn`.

## Main Assets

- `res://assets/3dmodels/players/stylized_war_plane.glb`: current player plane model.
- `res://assets/3dmodels/players/phoenix_90_sci-fi_vtol.glb`: unused/backup player model.

## Current State

The game can launch into the main scene and allows the player to control the plane over the ocean environment. The environment is generated procedurally through scripts:

- Speed lines on the ocean surface.
- Rounded white clouds.
- Cartoon islands with sand bases, grass tops, sand paths, small ponds, trees, and rocks.
- Player bullets, enemy planes, and explosion effects.

## Possible Next Steps

Natural next development steps include:

- Add more bullet and enemy types.
- Add collisions between enemies and the player.
- Add health and score systems.
- Add enemy wave spawning.
- Add mobile touch controls or a virtual joystick.
- Add explosions, sound effects, and gameplay UI.
