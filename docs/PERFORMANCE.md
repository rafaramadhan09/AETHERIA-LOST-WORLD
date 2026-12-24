# Mobile Performance Budget

## Goal

First Android APK target: **<= 200 MB**. This is a target only; measure every export.

## Prototype defaults

- Godot Compatibility renderer.
- No real-time shadows in the current prototype.
- Primitive meshes and simple materials instead of high-resolution texture packs.
- Small enemy count and bounded encounter range.
- One directional light.
- No post-processing effects enabled.

## Initial art budgets (to validate)

| Asset | Initial target |
|---|---:|
| Aren mobile mesh | 8k-20k triangles |
| Common enemy | 2k-6k triangles |
| Environment props | Prefer under 1k triangles each |
| Main character textures | 1K maximum initially |
| Environment textures | 512-1K initially |
| Active nearby enemies | 5-8 initially |

These are starting guidelines, not guarantees. Actual frame rate depends on device GPU/CPU, resolution, thermal state, physics, and asset complexity.

## Testing checklist

- Test on at least one 4 GB RAM Android device and one lower-end device if available.
- Check frame pacing after 10 minutes, not only during a short run.
- Monitor memory use while moving around the village/forest.
- Test touch input on different aspect ratios.
- Profile draw calls and physics bodies before adding more foliage.
- Add LOD/visibility ranges and region streaming before making the map larger.
- Verify exported APK size after Android templates and assets are included.

Do not promise a stable FPS or 200 MB package until measured on real hardware.
