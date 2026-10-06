# Asset Showcase Studio

A reusable filming room for generated 3D assets. The Godot project is the fast,
interactive workflow; the included Blender generator builds a matching studio
for higher-end Eevee or Cycles renders.

## What is included

- dark cyclorama room, layered turntable, emissive practicals, contact-friendly
  asset placement, and cyan/magenta key-rim lighting;
- one-key neutral softbox inspection with shaped reflections and a matte stage;
- toggleable textured-smooth and textured mesh-line presentation modes;
- automatic GLB/GLTF/OBJ/scene centering, grounding, and height/diameter fit;
- seven repeatable hero, inspection, detail, rear, top, and wide shots;
- orbit camera, manual free-fly camera, and a separate automated cinematic
  fly-through scene;
- clean PNG capture and fixed-frame movie recording helpers;
- a self-contained Blender studio generator with turntable, orbit, and
  fly-through animation ranges.

The Godot studio uses Forward+ by default for glow, screen-space reflections,
SSAO, TAA, and a room reflection probe. Mobile uses Godot's Mobile renderer.


See [the render comparison](docs/render-quality/README.md) for matched before/after
images, a Cycles hero, verified presets and possible further improvements.

![Top-down studio layout](docs/studio_layout.svg)

## Godot quick start

1. Open this folder in Godot 4.7 or newer; neutral lighting uses AreaLight3D.
2. Run the main scene.
3. Copy a model under `assets/showcase/<asset-name>/`.
4. In `scenes/showcase_studio.tscn`, select
   `Stage/Turntable/AssetSlot` and set either **Asset Scene** or
   **External Asset Path**.

The asset remains under a wrapper node. The loader merges visible
`MeshInstance3D` bounds, scales to both the stage height and diameter limits,
centers X/Z, and leaves an 8 mm turntable clearance for stable contact shadows.

For a one-off asset without editing the scene:

```bash
godot --path . -- --asset=res://assets/showcase/server_rack/server_rack.glb
```

GLB is the recommended interchange format. Export in meters, apply transforms,
use +Y up, and keep textures beside the model. Imported cameras, lights,
particles, MultiMeshes, and CSG are not used for automatic Godot bounds; static
GLB mesh hierarchies are the supported baseline.

## Controls

| Input | Action |
|---|---|
| `1`–`7` | Front, hero, right, top, detail, rear, and wide shot presets |
| Left/middle drag | Orbit the hero camera |
| Mouse wheel | Zoom |
| `Space` | Pause/resume turntable |
| `V` | Reverse turntable |
| `[` / `]` | Decrease/increase speed |
| `C` or `F` | Toggle hero and free-fly cameras |
| `R` | Reset camera and turntable angle |
| `L` | Toggle cyan/magenta glam and neutral inspection light |
| `M` | Toggle textured smooth and textured mesh-line presentation |
| `P` | Save a clean PNG; the overlay hides for the captured frame |
| `H` | Hide/show the overlay |
| RMB + mouse | Look around in free-fly mode |
| `WASD`, `Q/E`, `Shift` | Fly, descend/ascend, boost |

Mesh-line mode preserves the asset's original textured materials and applies a
subtle translucent cyan wire overlay. Existing per-mesh material overlays are
restored when returning to smooth mode. Tune `Mesh Line Color` on
`Stage/Turntable/AssetSlot`, or enable `Start With Mesh Lines` for a scene-owned
default. `Mesh Line Offset` keeps the wire slightly above the textured surface
without turning it into an X-ray view; adjust it only for unusually scaled
source meshes.

PNG captures are stored under `user://showcase_captures/`. Godot prints the
absolute file path in the Output panel after every capture.

## Record a turntable or fly-through

The helper starts Godot Movie Maker with a fixed FPS, hides the HUD, stops after
an exact frame count, keeps an AVI master, and uses FFmpeg to make an H.264 MP4.

```bash
./tools/render_godot_movie.sh \
  turntable recordings/server_rack.mp4 30 1920x1080 20 \
  res://assets/showcase/server_rack/server_rack.glb

./tools/render_godot_movie.sh \
  flythrough recordings/server_rack_fly.mp4 30 3840x2160 12 \
  res://assets/showcase/server_rack/server_rack.glb
```

Set `GODOT_BIN=/absolute/path/to/godot` if the binary is not named `godot` or
`godot4`. At the default 18 degrees/second, a complete turntable revolution is
20 seconds. For repeatable footage, record from a freshly launched scene.

## Blender workflow

Run this in a new or throwaway `.blend`: the generator intentionally clears the
current file before constructing the studio.

```bash
blender --background --python tools/blender/build_showcase.py -- \
  --asset /absolute/path/to/server_rack.glb \
  --output /absolute/path/to/server_rack_showcase.blend
```

Without `--asset`, it creates a polished placeholder. The generated master has
three edit-friendly ranges:

| Frames | Shot |
|---:|---|
| 1–240 | Locked camera, rotating asset |
| 241–480 | Orbiting camera, resting asset |
| 481–660 | Cinematic fly-through |

See `tools/blender/README.md` for render engines, stills, PNG sequences, GUI
usage, and validation. Encode a sequence with:

```bash
./tools/encode_png_sequence.sh \
  'renders/turntable/frame_%04d.png' recordings/turntable.mp4 30 1
```

## Validation

The Python validator checks project structure, resource paths, input actions,
known unsafe GDScript inference patterns, Python syntax, and shell syntax. Its
regression fixtures cover the two parser failures found during initial use.
These checks do not replace Godot's parser, resource importer, shader compiler,
or a Forward+ visual inspection.

Run the static checks, then the required engine-native wrapper:

```bash
python3 tools/validate_project.py
python3 tools/test_static_guards.py
GODOT_BIN=/absolute/path/to/godot ./tools/validate_godot.sh

blender --background /path/to/generated_showcase.blend \
  --python tools/blender/validate_showcase.py
```

`validate_godot.sh` performs two editor imports, scans their logs for parser and
shader failures, then runs the scene smoke test. The double import builds and
then rechecks Godot's global script-class and resource caches. It targets Godot
4.7 by default, rejects a different engine series, and prints the unique
temporary directory containing each run's logs. Set `GODOT_REQUIRED_SERIES`
only when deliberately checking another supported 4.x release.

## Project map

```text
scenes/showcase_studio.tscn       interactive studio
scenes/flythrough_showcase.tscn   automated cinematic shot
assets/showcase/                  drop-in model area
scripts/                          asset fit, cameras, lighting, turntable
materials/                        self-contained studio materials
shaders/mesh_lines.gdshader       scale-compensated textured wire overlay
tools/render_godot_movie.sh       fixed-frame Godot capture
tools/validate_godot.sh           two imports plus native smoke test
tools/live_test_asset_cleanup.py  PLY/BIN sync, API gates, and managed live test
tools/live_asset_smoke_test.gd    engine-native generated-GLB load assertion
tools/blender/                    Blender generator and validator
recordings/                       intended movie output folder
```

## Finite devlog reels

Use `python3 tools/render_showcase_reel.py path/to/plan.json artifacts/my-reel/latest` for a repeatable multi-asset reel. It uses the managed Godot 4.7 hardware runner and headless Gamescope, then produces a captioned 1080p video, clean footage and editable subtitles. See [the shot-list contract](specs/reel-capture.md). The Code Review Simulator adapter owns its PC asset pack and shot list in that project.

The default `high` capture preset uses full-resolution AO/reflections and improved
soft shadow filtering. `--quality final` renders at 3840×2160, downsamples to
1080p with Lanczos and uses slower CRF 16 encoding. `--quality preview` keeps the
normal project quality settings. Plans can also specify `"quality": "final"`.

For individual hero renders, reuse the managed Blender LTS runtime:

```bash
./tools/render_blender_showcase.sh \
  --asset assets/showcase/example/model.glb \
  --output artifacts/blender/latest/studio.blend --render-still
```

This defaults to neutral Cycles lighting, automatic OptiX/CUDA selection,
adaptive sampling up to 512 samples, denoising and 16-bit PNGs. The shared
`localhost/asset-pipeline:local` image must already be prepared. See
[render quality](specs/render-quality.md) for presets, still captures and boundaries.
