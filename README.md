# AETHERIA: LOST WORLD

Android-first, offline-first 3D anime action-adventure prototype.

**Current build: v0.3.0** — choose Swordmaster or Arcanist before entering Lumeria, switch between classes in-game, explore expanded forest and ancient ruins landmarks, and use the new Aetheria launcher emblem.

## Open the project

1. Clone this repository or download it using GitHub's **Code → Download ZIP**.
2. Open Godot Project Manager.
3. Choose **Import** and select this repository folder (the folder containing `project.godot`).
4. Open the project and run the main scene.

## Prototype features

- Third-person camera and player controller.
- Virtual joystick and on-screen action controls.
- Aren Veyr with first-launch combat-path selection: Swordmaster or Arcanist.
- Switch between Sword and Mage classes at any time from the in-game HUD.
- Sword melee, energy pistol, Aether area ability, dodge, and jump.
- Expanded continent with Lumeria, Whispering Forest, Moonlit Lake, Frostfall Ridge and Emberfall Ruins scenic regions.
- Layered fir-tree silhouettes, snowy mountain caps, atmospheric fog, directional shadows and 4x 3D antialiasing.
- Custom Aetheria launcher icon (classic and adaptive Android artwork).\n- Mobile HUD with drawn vector icons for attack, switch class, skill, dodge, jump and interact.
- Guardian NPC and first quest: defeat three forest monsters and return for rewards.
- Basic enemy AI, EXP, Gold, and local save system.
- Godot 4 Compatibility renderer defaults.

## Requirements

- Godot 4.x (Godot 4.3+ recommended).
- For Android export: Android SDK, compatible JDK, and Godot Android export templates.

## Mobile performance targets

- Android landscape.
- Compatibility renderer.
- Initial APK budget: **at most 200 MB**.
- Initial performance goal: stable 30 FPS on target Android phones.

These are development targets, not measured results. APK size and FPS must be verified after export and testing on real devices.

## Hybrid / offline-first design

Core movement, combat, quests, progression, and local saves work offline. Online services such as cloud saves, events, and leaderboards are optional future work. `scripts/online_service.gd` is only an integration hook; no live Laravel backend is included.

## Current art status

Aren and the environment in this prototype use lightweight procedural meshes. The environment is still generated from optimized 3D meshes. A production anime character model, fully rigged animation set, hand-authored material library, and cinematic effects are not included yet. This is an improved playable prototype, not a finished commercial game.

## Technology

- Godot 4
- GDScript
- Blender for future 3D character and environment assets
- Optional future backend: Laravel (PHP) + MySQL

See `docs/GAME_DESIGN.md` and `docs/PERFORMANCE.md` for the design scope and optimization plan.

## In-game update checker

- The game checks `update_manifest.json` on startup when an internet connection is available.
- When a newer version is published, an in-game dialog opens the GitHub Releases page.
- Set `version` in `project.godot` for each build, then update `version`, `minimum_supported_version`, and `notes` in `update_manifest.json`.
- To require a newer minimum version, raise `minimum_supported_version`. The dialog will mark that update as mandatory.
- The game does not silently replace its APK. Android must confirm installation of an update package.
- Enable the Android **INTERNET** permission when exporting so the version check can reach GitHub.
## Android tester APK

A public Android debug APK is published in the **v0.3.0 prerelease**:

- [Download AETHERIA-LOST-WORLD.apk](https://github.com/rafaramadhan09/AETHERIA-LOST-WORLD/releases/download/v0.3.0/AETHERIA-LOST-WORLD.apk)
- [Open the v0.3.0 GitHub Release](https://github.com/rafaramadhan09/AETHERIA-LOST-WORLD/releases/tag/v0.3.0)

The APK was exported with Godot 4.8 for armeabi-v7a and arm64-v8a. CI verified the project import, Android export, APK archive integrity, and a package size of 55,535,638 bytes (about 53 MiB), below the 200 MiB target.

This is a **debug-signed prototype build**, not a production-signed final game. Startup and gameplay on a physical Android device, touch controls, frame rate, thermals, and long-session stability still require device testing.


## Visual quality status

The v0.3.0 prototype has a more layered anime-inspired procedural Aren silhouette and a larger scenic world, but it still does **not** contain a production-quality Genshin-scale character model. The playable character and much of the environment are generated from Godot meshes. A true high-end anime character requires an original rigged and skinned 3D model, authored materials, facial/cloth/hair rigs, and a polished animation set. Those production assets are not included yet.

The new vector HUD icons are part of the actual game UI and are connected to the combat/movement callbacks. Camera drag remains available in the middle/right play area; the action cluster occupies the lower-right.
