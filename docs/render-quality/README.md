# Lighting and render guide

In Godot, press `L` to switch between cyan/magenta lighting and **Neutral
Softbox**. Neutral uses three broad lights, shaped reflections and matte staging.
Use it to inspect textures and material response. Press `P` to capture a clean
PNG or use the [movie helper](../../README.md#record-a-turntable-or-fly-through)
for a turntable or fly-through.

For a neutral hero still in Blender, run the generator with these options. It
uses the procedural placeholder when you omit `--asset`.

```sh
blender --background --python-exit-code 1 --python tools/blender/build_showcase.py -- \
  --look neutral --quality final --render-still --output renders/hero/studio.blend
```

See the [Blender guide](../../tools/blender/README.md) for rendering options and
[render quality spec](../../specs/render-quality.md) for the lighting setup.
