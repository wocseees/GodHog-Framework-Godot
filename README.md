# GodHog Framework (Godot 4)

A 3D Sonic-style momentum platformer framework for **Godot 4**, originally ported from a Roblox physics engine (`DSE`) and expanded with modern Boost-era mechanics.

> **Licensing & Assets Notice:** The MIT License ([LICENSE](LICENSE)) applies to the framework's source code only. Some 3D models, animations, textures, music, sound effects, and voice clips in this workspace belong to third-party copyright holders — see [Asset Licensing Warning](#asset-licensing-warning) before publishing a public fork.

## Table of Contents

- [Features](#features)
- [Requirements](#requirements)
- [Installation & Running](#installation--running)
- [Controls](#controls)
- [Folder Layout](#folder-layout)
- [Systems Overview](#systems-overview)
  - [1. Autoloads](#1-autoloads)
  - [2. Core Math & Physics Helpers](#2-core-math--physics-helpers)
  - [3. Characters, Rigs & Per-Rig Settings](#3-characters-rigs--per-rig-settings)
  - [4. Movement, Physics, Boost, Drift & Water Run](#4-movement-physics-boost-drift--water-run)
  - [5. Animations, Trails & VFX](#5-animations-trails--vfx)
  - [6. Input, Buttons & Sticks](#6-input-buttons--sticks)
  - [7. Super Forms & Transformation Cutscene](#7-super-forms--transformation-cutscene)
  - [8. Audio & Music](#8-audio--music)
  - [9. Combat, Enemies & Death Camera](#9-combat-enemies--death-camera)
  - [10. Grind Rails](#10-grind-rails)
  - [11. Interactive Stage Objects](#11-interactive-stage-objects)
  - [12. GoalRing & Results Screen (S–E)](#12-goalring--results-screen-se)
  - [13. 2D Sections & Automation Zones](#13-2d-sections--automation-zones)
  - [14. HUD & UI](#14-hud--ui)
  - [15. Title Screen, Loading & Pause Menu](#15-title-screen-loading--pause-menu)
- [Credits & Attribution](#credits--attribution)
- [Asset Licensing Warning](#asset-licensing-warning)
- [License](#license)

## Features

- **Characters & Super Forms:** Sonic (`Sonic.tscn`), Tails (`Tails.tscn`), Knuckles (`Knuckles.tscn`), and Super Sonic (`Super.tscn`), each with Inspector-exposed parameters and directly editable `Jumpball`, `Spindashball`, `Boost`, `AirKick`, and `TrailsNode3D` child nodes.
  - **Super Sonic:** free-flight `Super Fly` (with looping wind audio), faster `Super Boost`, golden rig swap.
  - **Super Tails:** infinite flight with Boost and Ring magnet (ignores `GoalRing`, `DashRing`, `RainbowRing`).
  - **Super Knuckles:** Boost during Glide and a landing shockwave.
- **Physics & Movement:** slope/wall/ceiling alignment, `Boost` and `Air Boost`, `Water Run` with vertex surface dip and wake foam, `Drift`, `Spindash`, `Homing Attack`, `Light Speed Dash`, and `Grind Rails` (with wall bounce/reverse).
- **Stage Objects & Enemies:** Rings, Spilled Rings, Springs, Wide Springs, Dash Panels, Dash Ramps, Dash Rings, Rainbow Rings, Checkpoints, Item Boxes, Pulleys, Spikes, Automation zones, `2D.tscn` Path3D camera sections, `Efighter` and `Spinner` enemies, and `GoalRing` with marker-based finish camera and `S–E` rank Results screen.
- **UI & Menus:** Title screen with 3D character display, threaded loading screen with animated 3D-style assembling cone icon, pause menu (graphics, volume, key rebinding, character and ability toggles), HD HUD with jitter-free timer slots.
- **Debugging:** Built-in debug overlay (`L`) with raycast visualization and telemetry.

## Requirements

- **Godot Engine:** `4.7+` (tested on `4.7.2`, `Forward Plus` renderer).
- **Git + Git LFS:** Required to pull large binary assets (`.res`, `.glb`, audio, textures).

## Installation & Running

```bash
git lfs install
git clone https://github.com/wocseees/GodHog-Framework-Godot.git
cd GodHog-Framework-Godot
```

1. Open the project folder in **Godot 4.7+**.
2. Wait for the initial asset import to finish.
3. Press `F5` to launch the main scene (`scenes/title/Main.tscn`), or open `scenes/levels/Level.tscn` directly to test the stage.

## Controls

All gameplay keys can be rebound in **Pause → Controls** (saved to `user://settings.cfg`).

| Action | Default Key | InputMap Action |
|---|---|---|
| Move | `W` / `A` / `S` / `D` | `move_up`, `move_down`, `move_left`, `move_right` |
| Camera | Mouse / Right Stick | — |
| Jump / Homing Attack / Fly | `Space` | `jump` |
| Roll / Spindash | `E` | `roll` |
| Boost / Air Boost | `Shift` | `boost` |
| Drift | `Ctrl` | `drift` |
| Super Transform (50+ Rings) | `T` | `super_transform` |
| Super Sonic Flight | `Y` | `super_fly` |
| Secondary Action | `Q` | `secondary_action` |
| Tertiary Action | `R` | `tertiary_action` |
| Pause | `Esc` | — |
| Debug Overlay (raycasts) | `L` | — |

## Folder Layout

```text
GodHog-Framework-Godot/
├── addons/
│   └── sky_3d/              # Atmospheric sky & day/night cycle plugin (MIT)
├── assets/
│   ├── audio/               # Music, sound effects, and voice clips
│   ├── models/              # Character models, animations (.res), boost, objects, enemies
│   ├── shaders/             # Shaders (water, boost, aura, jumpball, fx)
│   └── textures/            # HUD, effects, fonts, and stage textures
├── scenes/
│   ├── effects/             # Boost, Effects, Emeralds, Shockwave, Transform
│   ├── hud/                 # Hud, Cards, Results, Button, Mobile
│   ├── levels/              # Level.tscn
│   ├── menu/                # Loading.tscn, Env.tscn
│   ├── objects/             # 2D, Automation, Goal, Ring, Spring, Rail, Efighter, etc.
│   ├── player/              # Sonic, Tails, Knuckles, Super, abilities/*.tres
│   └── title/               # Main.tscn
├── scripts/
│   ├── autoload/            # Game.gd, Loader.gd, Debug.gd
│   ├── core/                # Cframe, Collision, Preload, Raycast, Vec
│   ├── effects/             # Shockwave, Sunflare, Transform
│   ├── hud/                 # Boost, Cards, Flash, Hud, Results, Reticle
│   ├── menu/                # Coneicon, Display, Env, Loading, Pause
│   ├── objects/             # Level objects and enemy logic
│   ├── player/              # Controller, physics, animation, rigs, audio, super form
│   └── title/               # Main.gd
├── .gitattributes           # Git LFS tracking and line-ending normalization
├── .gitignore               # Godot cache, builds, secrets, and temp exclusions
├── LICENSE                  # MIT License (framework source code)
├── project.godot            # Engine configuration and InputMap
└── README.md
```

## Systems Overview

### 1. Autoloads

- **Purpose:** Global singletons accessible from any scene.
- **Files:**
  - `scripts/autoload/Game.gd` (`GameManager`) — lives, score, rings, selected character, checkpoint state, graphics/audio/camera settings, and key rebinding (`DefaultKeybinds`, `Rebindactionkey`, `Savesettings`, `Loadsettings`).
  - `scripts/autoload/Loader.gd` (`LoadManager`) — background threaded preloading for shaders, audio, and character scenes (`Tails.tscn`, `Knuckles.tscn`).
  - `scripts/autoload/Debug.gd` (`DebugOverlay`) — toggles (`L`) raycast drawing via `ImmediateMesh` and runtime telemetry.
  - `scenes/hud/Cards.tscn` (`ItemCardUI`) — item pickup notification cards.
- **Extending:** Add new rebindable actions to `DefaultKeybinds` in `Game.gd` and `ActionLabels` in `scripts/menu/Pause.gd`.

### 2. Core Math & Physics Helpers

- **Purpose:** Vector/basis math and physics helpers ported from the `DSE` architecture.
- **Files:** `scripts/core/Cframe.gd`, `Vec.gd`, `Raycast.gd`, `Collision.gd`, `Preload.gd`.
- **How it works:** Provides plane projections, basis/angle conversion (`Angletorbx`/`Anglefromrbx`), unified raycast wrappers integrated with `DebugOverlay`, and a cached resource preloader.

### 3. Characters, Rigs & Per-Rig Settings

- **Purpose:** Seamless switching between Sonic, Tails, Knuckles, and Super Sonic with full per-character Inspector customization.
- **Files:**
  - Scenes: `scenes/player/{Sonic,Tails,Knuckles,Super}.tscn`.
  - Scripts: `scripts/player/{Player,Rig,Charinfo,Abilities}.gd`.
  - Ability resources: `scenes/player/abilities/{Sonic,Tails,Knuckles,Super}.tres`.
- **How it works:** `Sonic.tscn` hosts the main player controller. Switching to `tails`, `knuckles`, or `super_sonic` via `Morph()` / `Ensuresuperrig()` instantiates the rig scene, applies its `Rig.gd` Inspector settings (`Camera Settings`, `Boost`, `Drift`, `Super Flight`, `Trail Settings`, `CharInfo Physics`, `Abilities`), and detaches its `Jumpball`, `Spindashball`, `Boost`, `AirKick`, and `TrailsNode3D` nodes under `Visual` so they remain visible when the body mesh hides during jumps/spindashes.
- **Customizing:** Open any character `.tscn` to tweak parameters on the root node or swap meshes/materials directly on its effect child nodes.

### 4. Movement, Physics, Boost, Drift & Water Run

- **Purpose:** High-speed momentum platforming across ground, slopes, walls, ceilings, water, and mid-air.
- **Files:** `scripts/player/{Player,Move,Accel,Collide,Drift,Lsd,Consts}.gd`.
- **How it works:** State machine (`Constants.State`), local velocity projection (`Spd`/`Gspd`), surface/gravity alignment, energy-based `Boost` (replenished by Rings and Score), `Drift` with lateral camera assist, `Light Speed Dash` along ring trails, and `Water Run` at boost speed with shader-driven vertex dip and wake foam (`Water.gdshader`).

### 5. Animations, Trails & VFX

- **Purpose:** Character animation playback, ribbon trails, and boost/aura effects.
- **Files:**
  - `scripts/player/{Anim,Speeds,Trail,Tailball,Aura}.gd`
  - `scripts/effects/{Shockwave,Sunflare,Transform}.gd`
  - `scenes/effects/{Boost,Effects,Emeralds,Shockwave,Transform}.tscn`
  - `assets/shaders/{Water,Airkick,Jumpball,Supersonicaurashell}.gdshader`
- **How it works:** `Anim.gd` manages the `AnimationTree`, `Trail.gd` draws a dynamic ribbon from `TrailsNode3D` markers. Tails, Knuckles, and Super Sonic each use duplicated copies of Sonic's 6 original Boost `StandardMaterial3D` files (`assets/models/{tails,knuckles,super_sonic}/materials/boost/`). Tails and Knuckles use their native idle variations, Goal Ring result animations, and preserved `Idle2` / `IdleSleep*` clips.

### 6. Input, Buttons & Sticks

- **Purpose:** Unified input polling for keyboard, mouse, and gamepad.
- **Files:** `scripts/player/{Input,Button,Sticks}.gd`.
- **How it works:** Samples `InputMap` into `AppInput`, handles hold/press/release states, and restricts movement during cutscenes, pause, and 2D sections (left/right only).

### 7. Super Forms & Transformation Cutscene

- **Purpose:** Super transformation at `50+` Rings, ring drain, and form-specific abilities.
- **Files:** `scripts/player/Super.gd`, `scenes/effects/{Transform,Emeralds}.tscn`, `scripts/player/Powerups.gd`.
- **How it works:** `Starttransform()` plays the Chaos Emerald gather sequence, switches to `CutsceneCam`, triggers a white screen flash (`Flash()`), and eases smoothly back to the gameplay camera (`Updatecamreturn()`). Switching characters mid-cutscene invokes `Stopcam(self, false)` and `Clearflash()` so neither the camera nor the flash stays stuck. Detransforming runs `Restoreeffects()` to hide all active Super effect meshes and stop the `SuperFly` wind loop.

### 8. Audio & Music

- **Purpose:** Centralized SFX, material footsteps, character voices, and music playback.
- **Files:** `scripts/player/{Sounds,Sfx,Music}.gd`.
- **How it works:** `Soundmanifest` (`Sounds.gd`) preloads SFX, per-character voice sets, and surface footsteps (`dirt`, `grass`, `metal`, `plastic`, `sand`, `snow`, `water`). `Sfx.gd` enforces cooldowns and handles looping sounds (`TailsFly`, `SuperFly`, `KnucklesGlide`, `BoostLoop`).

### 9. Combat, Enemies & Death Camera

- **Purpose:** `Homing Attack`, enemy AI, damage/ring loss, and obstacle-free death camera framing.
- **Files:** `scripts/player/Homing.gd`, `scripts/objects/{Efighter,Spinner,Target,Spikes}.gd`.
- **How it works:** Any `BaseObject` (`scripts/objects/Object.gd`) with `HomingTarget = true` is targetable by Homing Attack. On a fatal hit with 0 Rings, `Pickdeathcampos()` raycasts 8 candidate side/rear angles around the player to avoid walls and the attacker's back; falling below `VoidKillY` after a fatal hit triggers `Ondeathcomplete()`.

### 10. Grind Rails

- **Purpose:** Spline and straight rail grinding with lane switching.
- **Files:** `scripts/objects/{Rail,Railpath}.gd`, `scenes/objects/{Rail,Railpath}.tscn`.
- **How it works:** Supports balance, leaning, spark particles (`RailGrindSparks`), left/right rail switching (`RailSwitch*`), and wall bounce/reversal (`Checkwall` / `Bouncewall`).

### 11. Interactive Stage Objects

- **Purpose:** Reusable level-building blocks.
- **Files:** `scripts/objects/{Object,Objects,Common,Ring,Spilled,Spring,Panel,Ramp,Dashring,Rainbow,Checkpoint,Itembox,Pulley}.gd` and `scenes/objects/*.tscn`.
- **Extending:** Inherit from `BaseObject` (`scripts/objects/Object.gd`) to register automatically in the `DSE_Object` group. Set `HomingTarget = true` for Homing Attack lock-on.

### 12. GoalRing & Results Screen (S–E)

- **Purpose:** Stage completion sequence, marker-driven camera, and rank evaluation.
- **Files:** `scripts/objects/Goal.gd`, `scripts/hud/Results.gd`, `scenes/objects/Goal.tscn`, `scenes/hud/Results.tscn`.
- **How it works:** Touching the GoalRing triggers a white flash, the `Touch` animation, timer freeze, and locks the player and finish camera to `PlayerMarker` / `CameraMarker`. `Results.gd` displays time, rings, score, bonuses, and rank (`S`, `A`, `B`, `C`, `D`, `E`).

### 13. 2D Sections & Automation Zones

- **Purpose:** Classic 2D gameplay stretches and automated high-speed paths (loops/tunnels).
- **Files:** `scripts/objects/Gate.gd` (`scenes/objects/2D.tscn`), `scripts/objects/Automation.gd` (`scenes/objects/Automation.tscn`).
- **How it works:** Entering `2D.tscn` locks the camera sideways along a `Path3D`, disables mouse camera rotation, restricts input to left/right (with working `Skid`), and hides the trigger box while inside. `Automation.tscn` guides the player forward or backward while still allowing Boost and Jump exits.

### 14. HUD & UI

- **Purpose:** In-game display for rings, timer, score, boost gauge, homing reticle, and flashes.
- **Files:** `scripts/hud/{Hud,Boost,Cards,Flash,Results,Reticle}.gd`, `scenes/hud/*.tscn`.
- **How it works:** Fixed-width `TimeSlots` prevent timer text jitter, boost gauge color adapts to the active character, and the gauge hides automatically when `CanBoost` is disabled.

### 15. Title Screen, Loading & Pause Menu

- **Purpose:** Entry flow, character selection, threaded loading, and runtime settings.
- **Files:**
  - `scripts/title/Main.gd`, `scenes/title/Main.tscn`
  - `scripts/menu/{Display,Env,Loading,Coneicon,Pause}.gd`, `scenes/menu/{Loading,Env}.tscn`
- **How it works:** `Main.gd` displays a 3D preview scene (`Display.gd`). `Loading.gd` loads levels asynchronously with framework tips and a procedural assembling cone icon (`Coneicon.gd`). `Pause.gd` handles graphics presets, volume, key rebinding (including `Boost`, `Drift`, `Roll / Spindash`, `Super Transform`, `Super Fly`), character switching, and live ability toggles.

## Credits & Attribution

Information below is taken directly from `scenes/title/Main.tscn` and license files inside the repository.

### Team
- **FoxEL** — Owner, Main Developer
- **CoolJJGamer** — Scripter, Developer
- **bobby025414** — Audio Bug Fixes
- **LOLDude** — Logo

### Third-Party Plugins & Open Assets
- **Sky3D (`v2.1`)** — Cory Petkovsek, J. Cuéllar, and Contributors — **MIT License** (`addons/sky_3d/LICENSE.txt`)
  - `Milkyway.jpg` — *The Milky Way panorama*, ESO / S. Brunier — **CC BY 4.0**
  - `MoonMap.png` — Copyright (c) 2019 GPoSM — **MIT License**
- **`assets/audio/sound/super_sonic/Superfly.ogg`** — `Howling_wind.ogg`, Wikimedia Commons — **Public Domain / CC0**
- **Other assets (models, animations, textures, music, SFX, voice clips, fonts)** — *source/license details pending owner confirmation*

## Asset Licensing Warning

The **MIT License** applies **only to the framework's source code**.

This workspace currently contains third-party assets that **cannot be redistributed in a public open-source repository** without permission from the copyright holder:
- Character, enemy, and object 3D models and skeletal animations from *Sonic* games (intellectual property of **SEGA**).
- Music, sound effects, and voice clips from *Sonic* games (including files from *Sonic Unleashed Sound Pack* — **SEGA**).
- Any commercial or non-free fonts/textures without redistribution rights.

Before making the repository public, either:
1. Keep the repository **Private** / distribute copyrighted assets separately, or
2. Replace them with original or CC0/MIT-licensed assets with proper attribution.

## License

Framework source code is released under the **MIT License** — see [LICENSE](LICENSE).

Discord: https://discord.gg/EEE6NQh6YX
