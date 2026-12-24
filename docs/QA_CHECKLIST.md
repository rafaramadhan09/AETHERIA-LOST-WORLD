# AETHERIA: LOST WORLD — QA checklist

## v0.3.0 changes
- [x] Expanded the walkable base terrain to a large continent footprint.
- [x] Added scenic region transitions and gates for Whispering Forest, Moonlit Lake, Frostfall Ridge and Emberfall Ruins.
- [x] Added layered fir trees, mountain caps, shoreline rocks and Aether crystal landmarks.
- [x] Refined Aren's procedural silhouette with layered hair, readable eyes, coat panels, cape, gloves, boots and weapon details.
- [x] Added vector-drawn icon buttons for attack, class switch, skill, dodge, jump and interact.
- [x] Kept each HUD icon button connected to the existing player/gameplay callback.
- [x] Adjusted touch camera-drag bounds to reduce overlap with the lower-right action cluster.
- [x] Increased 3D MSAA and anisotropic filtering settings.

## Runtime tests still required
- [ ] Confirm first launch opens class selection before the world.
- [ ] Select Swordmaster, enter Lumeria, and verify sword melee and Aether Burst.
- [ ] Switch to Arcanist in-game and verify staff appearance, ranged Aether bolts, and Arcane Nova.
- [ ] Switch back to Swordmaster and confirm class label and visuals update.
- [ ] Confirm selected class persists after saving and relaunching.
- [ ] Test joystick movement, camera drag, attack, class switch, skill, dodge, jump and interact on Android touchscreen.
- [ ] Explore all four new regions and check for gaps, collision issues, and performance drops.
- [ ] Confirm there are no parser/resource errors in Godot 4.8.
- [ ] Export/install on a real Android device; measure APK size, startup, FPS, thermals and memory.

## Art scope

The anime-inspired refinements are procedural mesh work, not a finished hand-authored character asset. A production-quality model comparable to large commercial anime RPGs still requires an original rigged 3D model, authored materials and polished animations. Those assets are not included in this build.

## Test status

These source changes are not evidence of device QA. Android export, APK integrity and actual on-device gameplay must be confirmed by the GitHub Actions run and physical-device testing before describing this release as verified.
