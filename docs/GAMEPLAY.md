# Thunder Wings - Gameplay Description

## Genre

Thunder Wings is a vertical-screen, top-down 3D fighter-plane game. The current gameplay direction is arcade shooter, where the player controls a plane inside a limited play area.

## Current Experience

The player views the plane from above. Below the plane is a stylized ocean scene with blue water, white clouds, cartoon islands, and motion streaks. The plane always points toward the top of the screen, creating the feeling that it is flying forward.

The environment scrolls downward to simulate flight speed.

## Controls

Current keyboard controls:

- `Left Arrow` or `A`: move left.
- `Right Arrow` or `D`: move right.
- `Up Arrow` or `W`: move upward on the screen.
- `Down Arrow` or `S`: move downward on the screen.

Touch controls are currently hidden. The four-arrow button creation code still exists in `scripts/main.gd` and can be re-enabled later.

## Plane Behavior

- The plane moves on the X/Z plane.
- The plane is clamped inside the camera play area.
- The plane nose always points toward the top of the screen.
- Moving right lowers the right wing.
- Moving left lowers the left wing.
- The propeller spins continuously around its own center.
- Pressing or holding `Z` fires glowing bullets.
- The plane is positioned above the clouds and ocean to communicate altitude.

## Environment

### Ocean

The ocean uses a bright blue color, a subtle haze layer, and a reflection probe to create depth.

### Speed Lines

Dark-blue translucent streaks scroll across the ocean. Their purpose is to make the plane feel fast.

### Clouds

Clouds are rounded white clusters that scroll through the scene. They sit below the plane and can receive the plane shadow when lighting conditions allow it.

### Islands

Islands are procedurally generated in a stylized cartoon style:

- Sand/orange island body.
- Green grass top.
- Yellow sand paths.
- Small pond.
- Tree and rock cluster.

Islands scroll slowly over the ocean and act as background landmarks.

### Enemies

Enemy planes use `phoenix_90_sci-fi_vtol.glb`. They spawn near the top of the screen every `10` seconds and drift downward so the player can shoot them. Each enemy fires red bullets after a random delay.

### Bullets And Explosions

Player bullets are glowing yellow/orange projectiles. Enemy bullets are glowing red projectiles. When a player bullet hits an enemy plane, the bullet is removed, the enemy disappears, and an explosion effect plays at the enemy position. When the player is hit by an enemy bullet, the player plane disappears.

## Current Gameplay Loop

The current prototype loop is:

1. The game launches into the main scene.
2. The player controls the plane inside the camera area.
3. Ocean, clouds, islands, and speed lines scroll past.
4. The plane banks visually according to steering direction.
5. Enemy planes spawn every 10 seconds.
6. The player shoots enemies with `Z`.

There is no score, win condition, or lose condition yet.

## Future Gameplay Directions

Recommended next systems:

- Enemy return fire.
- More player bullet types.
- More enemy types.
- Player health.
- Score and waves.
- Power-ups.
- Boss stages.
- UI for score, health, and weapon state.
