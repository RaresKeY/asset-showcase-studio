# Render quality comparison

The neutral Godot studio now uses three area softboxes, shaped reflection panels,
soft geometric shadows, restrained ambient illumination and local bounce during
high/final capture. Its matte product surface and smooth circular backdrop keep
the asset readable without the colored practicals. `L` restores the cyan/magenta
look, including the original set and reflection probe.

## Use the presets

```sh
# Capture a project-owned Godot shot list at 4K, deliver at 1080p.
python3 tools/render_showcase_reel.py path/to/plan.json artifacts/my-reel/latest --quality final

# Generate a reusable Blender scene and render its neutral hero image.
./tools/render_blender_showcase.sh \
  --asset assets/showcase/example/model.glb \
  --output artifacts/blender/latest/studio.blend --render-still
```

Godot defaults to `high`; `preview` keeps the interactive effect quality.
The Blender wrapper defaults to neutral/final: Cycles, automatic OptiX/CUDA,
adaptive sampling capped at 512, denoising and 16-bit RGB PNG. Its prepared
shared runtime is required; the wrapper does not install or build it.
See [the render contract](../../specs/render-quality.md) for still capture,
overrides, ownership and costs.

## Verification

Run the project static guards and managed engine validation before capture.
Validate visual quality with assets you have permission to distribute.

## Possible further work

These are options, not implemented features:

- Match the Blender camera and asset transforms to every Godot JSON shot, then
  produce a Cycles version of the full reel.
- Add a selectable photographic HDRI or per-asset softbox placement for products
  that need different reflection shapes.
- Add EXR output and a compositing workflow for highlight recovery and grading.
- Improve the source assets' bevels, normal maps and material roughness where
  close-up quality is limited by the original models.
