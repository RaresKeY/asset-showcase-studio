# Render quality

`scenes/showcase_studio.tscn`, `scripts/showcase_studio.gd`,
`scripts/neutral_backdrop.gd`, the stage and backdrop materials, and
`shaders/studio_reflections.gdshader` own Godot lighting and presentation. The
Godot studio uses Forward+ on desktop and a Mobile rendering profile.

## Neutral studio

Three broad key, fill and rim lights illuminate the asset in Neutral Softbox
mode. The key and rim cast soft geometric shadows. Embedded rectangular
softboxes in the reflection environment shape the highlights on metal without
displaying the panels in the background. The platform is matte, bloom is
disabled, and a smooth circular floor-to-wall sweep encloses the usual orbit.
Switching to Cyan / Magenta restores the original lights, reflections and set.

The mesh-line mode adds a material overlay with a scale-compensated offset.
Toggling back to smooth mode restores the original material overlays. The
interactive PNG and single-shot movies use the studio scene and its render
settings.

## Blender studio

`tools/blender/build_showcase.py` builds a separate studio with placeholder and
optional asset import, lighting, cameras and editable animation ranges. Its
neutral look uses a matte pedestal and white area lights. Final quality uses
adaptive sampling, denoising and 16-bit PNG output. With the automatic engine,
final quality selects Cycles and automatic device selection tries OptiX then
CUDA. See the [Blender guide](../tools/blender/README.md) for options and the
native file validator.
