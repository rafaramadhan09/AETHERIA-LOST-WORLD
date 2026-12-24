# AETHERIA: LOST WORLD — QA checklist

## Static review completed
- [x] Enemy instances use the declared `AetheriaEnemy` script class instead of assigning script-specific fields to a base `CharacterBody3D` variable.
- [x] Quest kill progress increments only after accepting the guardian quest.
- [x] Accepting the quest refreshes forest enemies, so pre-quest kills cannot make the objective impossible.
- [x] Dodge direction follows the camera-relative movement direction.
- [x] Update manifest is checked over HTTPS; update installation is delegated to Android.

## v0.2.0 changes to validate
- [ ] Confirm first launch opens class selection before the world.
- [ ] Select Swordmaster, enter Lumeria, and verify sword melee and Aether Burst.
- [ ] Switch to Arcanist in-game and verify staff appearance, ranged Aether bolts, and Arcane Nova.
- [ ] Switch back to Swordmaster and confirm class label and visuals update.
- [ ] Confirm selected class persists after saving and relaunching.
- [ ] Verify the new Android launcher icon on a physical device.

## Runtime tests still required
- [ ] Open the project in Godot 4.8 and confirm there are no parser or resource errors.
- [ ] Run the main scene and verify the player lands on the ground and camera collision behaves.
- [ ] Test joystick movement, camera drag, attack, weapon switch, Aether skill, dodge, and jump on an Android touchscreen.
- [ ] Accept the guardian quest, defeat three monsters, return to the guardian, and claim the reward.
- [ ] Defeat monsters before accepting the quest and verify the quest can still be completed after acceptance.
- [ ] Die, revive, and verify movement and combat work again.
- [ ] Close/reopen the game and verify local save data and quest progress.
- [ ] Test update manifest with a higher version and verify the in-game prompt opens the Releases page.
- [ ] Export/install on a real Android device; measure APK size, startup, FPS, thermals, and memory.

## Current test status

The v0.1.0 baseline was built in [GitHub Actions run #14](https://github.com/rafaramadhan09/AETHERIA-LOST-WORLD/actions/runs/51603006575). The v0.2.0 build will be verified by the workflow triggered by this update.
- [x] Godot 4.8 headless editor import and GDScript validation.
- [x] Android debug APK export for armeabi-v7a and arm64-v8a.
- [x] APK ZIP integrity check.
- [x] APK size check: 55,535,638 bytes (about 53 MiB), below the 200 MiB target.
- [x] APK and SHA-256 file uploaded to the public [v0.1.0 baseline Release](https://github.com/rafaramadhan09/AETHERIA-LOST-WORLD/releases/tag/v0.1.0).

Not yet verified on a physical Android device: main scene startup, touch controls, complete quest/combat loop, save/reload, FPS, memory, thermals, and long-session stability. The release is a debug-signed prototype APK; do not treat the unchecked device tests as passed or the prototype as a finished commercial game.
