# AETHERIA: LOST WORLD — QA checklist

## Static review completed
- [x] Enemy instances use the declared `AetheriaEnemy` script class instead of assigning script-specific fields to a base `CharacterBody3D` variable.
- [x] Quest kill progress increments only after accepting the guardian quest.
- [x] Accepting the quest refreshes forest enemies, so pre-quest kills cannot make the objective impossible.
- [x] Dodge direction follows the camera-relative movement direction.
- [x] Update manifest is checked over HTTPS; update installation is delegated to Android.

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
The project has not yet passed a Godot runtime or Android device test in this environment. Do not treat the unchecked items as passed. The Android CI workflow is configured to import/validate the project and export a debug APK, but the latest GitHub Actions run reports failure with zero jobs returned by the GitHub API, so no compiler/export logs or APK artifact are currently available.
