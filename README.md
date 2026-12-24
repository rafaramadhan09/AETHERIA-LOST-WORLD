# AETHERIA: LOST WORLD

Android-first, offline-first 3D anime action-adventure prototype.

## Download the project source

Download the complete Godot project archive: [AETHERIA-LOST-WORLD-v0.1.zip](./AETHERIA-LOST-WORLD-v0.1.zip)

Extract the archive, then import the folder containing `project.godot` using Godot Project Manager.

## Prototype contents

- Third-person camera and player controller
- Touch joystick and on-screen action controls
- Aren Veyr procedural placeholder character
- Sword melee, energy pistol, Aether area ability, dodge, and jump
- Lumeria village and forest prototype area
- Guardian NPC and first quest
- Basic enemy AI, EXP, Gold, and local save system
- Godot 4 Compatibility renderer defaults

## Requirements

- Godot 4.x (Godot 4.3+ recommended)
- For Android export: Android SDK, compatible JDK, and Godot Android export templates

## Run

1. Clone or download this repository.
2. Extract the source ZIP if you downloaded the archive.
3. Import the folder containing `project.godot` into Godot.
4. Run the main scene.

## Mobile performance targets

- Android landscape
- Compatibility renderer
- Initial APK budget: **at most 200 MB**
- Initial performance goal: stable 30 FPS on target Android phones

These are development targets, not measured results. APK size and FPS must be verified after export and testing on real devices.

## Hybrid / offline-first design

Core movement, combat, quests, progression, and local saves work offline. Online services such as cloud saves, events, and leaderboards are optional future work. `scripts/online_service.gd` is only an integration hook; no live Laravel backend is included.

## Current art status

Aren and the environment in this prototype use lightweight procedural meshes. The final polished anime-style character, rig, animations, and art pass are not included yet. The project is a playable foundation, not a finished commercial game or APK.

## Technology

- Godot 4
- GDScript
- Blender for future 3D character and environment assets
- Optional future backend: Laravel (PHP) + MySQL

See `docs/GAME_DESIGN.md` and `docs/PERFORMANCE.md` for the design scope and optimization plan.
