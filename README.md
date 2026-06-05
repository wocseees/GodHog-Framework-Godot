# GodHog Framework

A momentum-based 3D platformer physics framework for Godot Engine 4, built around the movement feel of classic and modern Sonic the Hedgehog games. Designed as a developer foundation to help you quickly build high-speed 3D platformers.

## Overview

GodHog is an open-source Godot 4 framework that implements a complete Sonic-style physics pipeline from the ground up. The movement system is inspired by Sonic Adventure DX, Sonic Adventure 2, and Sonic Frontiers. All game object scripts are written to be standalone and easy to extend.

## Features

### Physics and Movement
- Full slope physics: the player aligns to wall and ceiling normals at speed, enabling loop-de-loops, wall runs, and inverted sections.
- Smooth acceleration, deceleration, and skidding on all ground types.
- Airborne physics with directional control and momentum carry-over.
- Speed cap system, configurable per character via @export variables.
- Rolling and Spindash with charge buildup.
- Light Speed Dash along ring trails.
- Air Kick and Bounce attack.

### Action Objects
- Springs (standard and wide) with configurable launch strength.
- Dash Panels for instant speed boosts on the ground.
- Dash Ramps for launching the player into the air at an angle.
- Dash Rings and Rainbow Rings for mid-air boosts.
- Grind Rails: spline-based rail system with smooth attachment, grinding physics, and jump-off.
- Item Boxes: breakable containers with power-up distribution and animated card display.
- Spike Traps: hazard objects that trigger the player hurt state.
- Homing Attack Targets: any node in the Homing group is automatically scannable.

### Combat
- Homing Attack: scans a forward cone for valid targets and locks on to the closest one. Chains between multiple targets.

### HUD and UI
- HUD displaying real-time ring count, score, and elapsed time.
- Global ItemCardUI autoload: displays animated power-up cards on item box break. Fully decoupled from the HUD.
- Ring flash effect on ring collection.
- Mobile Controls: built-in virtual joystick and on-screen buttons with touch input support.

### Performance and Architecture
- Asynchronous resource preloader (DSEResourcePreloader): caches shaders, audio, and scene resources at startup to eliminate stuttering during gameplay.
- Group-based UI communication: UI components register via Godot groups, removing hard-coded node path dependencies.
- Modular player script architecture: physics, input, animation, sound, homing, and collision are each managed by dedicated sub-scripts.

## Requirements

- Godot Engine 4.x (standard build, not Mono/C#)

## Getting Started

Clone the repository:

    git clone https://github.com/yourusername/godhog-framework.git

Open Godot Engine and import the project folder. Open scenes/levels/level.tscn or run the project directly.

## Controls

| Action           | Keyboard               | Gamepad              |
|------------------|------------------------|----------------------|
| Move             | W / A / S / D          | Left Stick           |
| Camera           | Mouse                  | Right Stick          |
| Jump             | Space                  | A / Cross            |
| Homing Attack    | Space (in air, near target) | A / Cross (in air) |
| Spindash         | S + Space (hold)       | Down + A (hold)      |

## Project Structure

    assets/         - Audio, textures, shaders, and fonts
    scenes/         - Godot scene files (.tscn)
      hud/          - HUD and UI scenes
      levels/       - Demo and sandbox levels
      objects/      - Action object scenes
      player/       - Player and mobile control scenes
    scripts/        - GDScript source files
      autoload/     - Global autoloaded singletons
      core/         - Shared math and collision helpers
      hud/          - HUD and ItemCardUI logic
      objects/      - Action object scripts
      player/       - Player physics, input, animation, and state machine

## License

This project is licensed under the MIT License. See the LICENSE file for details.


# DISCORD : https://discord.gg/EEE6NQh6YX