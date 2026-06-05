# Godhog Framework

A momentum-based 3D platformer physics framework built in **Godot 4**. Designed for high-speed gameplay inspired by classic and modern 3D Sonic physics, featuring robust wall-running, grinding, and combat mechanics.

## 🚀 Key Features

* **Slope & Momentum Physics**: Run 360 degrees around loops, walls, and ceilings. The player automatically aligns with the ground normal based on momentum.
* **Classic Action Objects**:
  * **Springs** (standard and wide) with custom strength.
  * **Dash Panels** and **Dash Ramps** for speed boosts.
  * **Dash Rings** and **Rainbow Rings** for aerial speed boosts.
  * **Grind Rails**: Easy-to-use spline-based grinding system.
  * **Item Boxes**: Breakable containers with various power-ups.
* **Decoupled Global UI System**:
  * Clean, responsive **HUD** displaying time, rings, and score.
  * Global autoloaded **ItemCardUI** overlay for displaying power-up cards with smooth animations, fully decoupled from the HUD to prevent game-state dependencies.
  * **Mobile Controls**: Built-in virtual joystick and buttons for touch-screen support.
* **Homing Attack**: Auto-targeting system that scans and locks onto targets in a forward cone.
* **Asynchronous Preloader (`DSEResourcePreloader`)**: Runs preloader tasks to cache shaders, materials, and audio files, preventing stuttering and FPS drops when items (like rings) are collected.

## 🛠️ Getting Started

### Prerequisites
* **Godot Engine 4.x** (Standard version)

### Installation & Launch
1. Clone this repository:
   ```bash
   git clone https://github.com/yourusername/godhog-framework.git
   ```
2. Open Godot Engine and import the project folder.
3. The default main scene is configured to run automatically. You can also open and run [level.tscn](level.tscn) directly to test the sandbox environment.

## 🎮 Controls

* **Move**: `W` / `A` / `S` / `D` (or Left Joystick on Gamepad/Mobile)
* **Jump**: `Space` (or Jump Button)
* **Homing Attack**: Press `Jump` in mid-air near a target.
* **Camera Orbit**: Mouse Movement (or Right Stick on Gamepad / Drag on Touchscreen)

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
