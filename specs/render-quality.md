# Render quality

## Ownership

`scenes/showcase_studio.tscn`, `scripts/showcase_studio.gd`, `scripts/neutral_backdrop.gd`, neutral stage/backdrop
materials and `shaders/studio_reflections.gdshader` own the neutral presentation.
`scripts/capture_quality.gd` owns runtime Godot capture overrides;
`tools/render_showcase_reel.py` owns capture resolution, encoding and reuse.
`tools/blender/build_showcase.py` and `tools/render_blender_showcase.sh` own the
independent Blender hero/turntable/orbit/fly-through path.

## Neutral presentation

Godot 4.7 is required for AreaLight3D. Three broad key/fill/rim lights expose the
asset; key and rim cast soft geometric shadows. Environment cubemap softboxes
shape metallic highlights without displaying those panels in the background.
Ambient illumination stays restrained, bloom is disabled, the platform is matte,
the cyan ring is hidden by default, and a smooth circular floor-to-wall sweep
replaces the architectural walls. The backdrop is generated once with indexed
geometry and analytic normals; it encloses the normal orbit without a floor/sky
edge. Exported
neutral energy controls and `neutral_show_accent` remain scene-owned.
Switching back to cyan/magenta restores the original lights, room reflection
probe, original floor/wall geometry, platform materials and accent ring.

The input asset's geometry, relative scale, PBR properties and camera recipe are
preserved. Godot presentation is rasterized, not path traced; interchange
approximations in source exporters remain visible. Capture SSIL supplies subtle
local bounce and is not a full global illumination solution.

## Capture presets

| Preset | Godot capture | Lighting/effects quality | Delivery |
| --- | --- | --- | --- |
| preview | 1920×1080 | Normal project defaults, no SSIL | H.264 CRF 18/medium |
| high (default) | 1920×1080 | 8192 shadow atlases, high soft filters, 4× MSAA + TAA, full-resolution AO/SSR/SSIL | H.264 CRF 18/medium |
| final | 3840×2160 | Same high effects at 4K | Lanczos to 1920×1080, H.264 CRF 16/slow |

Quality changes invalidate reused clips. Recording does not change interactive
project settings. High/final cost more GPU memory/time; no measured frame-time
or resident-memory guarantee is claimed.

`tools/capture_showcase_stills.gd` uses the same studio and shot-list camera
recipes. It captures each shot's midpoint (or optional `still_progress`), waits
32 frames and atomically replaces numbered PNGs. `stills.json` records recipes,
quality, capture and output dimensions. Invoke through Gamescope headless:

```sh
./tools/run_offscreen_capture.sh --resolution 3840x2160 -- \
  godot --verbose --path /workspace --audio-driver Dummy --resolution 3840x2160 \
  --script res://tools/capture_showcase_stills.gd -- \
  --plan=res://artifacts/my-plan.json --output=res://artifacts/stills/latest \
  --quality=final
```

The caller matches viewport resolution to the chosen preset. Still outputs are
1080p for final quality and native viewport resolution otherwise.

## Blender final preset

The managed wrapper reuses `localhost/asset-pipeline:local` (bundled Blender LTS),
mounts only this project, and requires hardware access through godot-podman.
`SHOWCASE_BLENDER_IMAGE` can select another prepared compatible image.
No runtime is downloaded or built implicitly.

Default wrapper choices: neutral look, Cycles final, OptiX then CUDA GPU selection,
512-sample cap, adaptive noise threshold 0.01/minimum 32, denoising, AgX with the
generator's existing compatibility fallback, and 16-bit RGB PNG output.
Neutral uses area lights, hides colored practicals/side monoliths, makes the
stage matte and disables bloom, depth of field and motion blur for detail clarity.
Its cyclorama is wide enough for the hero framing, with a smooth 48-segment sweep;
pedestal walls use smooth shading with flat horizontal surfaces.
Explicit `--look glam` retains the original colored set.

`--samples N`, `--device optix|cuda|cpu`, `--engine` and `--quality` are explicit
overrides. Missing requested GPU support fails instead of selecting CPU silently;
`--device cpu` is a deliberate fallback. GPU discovery is not proof of completed
GPU rendering; inspect the actual Cycles render log.

The existing Blender animation ranges and cameras are independent of the Godot
JSON shot list. This preset enables per-asset hero/final renders; it does not
claim camera parity or automatic Cycles rendering of every Godot reel shot.
