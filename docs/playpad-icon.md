# Playpad icon provenance

## Human and user requirements

The user requested one square raster project icon, preferably 1024×1024, that remains legible at 96–120 px. It must match the project's recorded colors, motifs, materials, perspective, and shape language. The user also prohibited lettering, labels, slogans, placeholder marks, and stock branding.

## Project evidence reviewed

- `README.md` describes a reusable 3D asset filming room with a dark cyclorama, turntable, and cyan/magenta key and rim lighting.
- `docs/studio_layout.svg` records a deep navy-black room (`#070a11`, `#090c14`), a blue-gray floor, a central circular turntable, cyan (`#37d8ff`) key light, and magenta (`#ff3eb5`) rim light.
- `scenes/showcase_studio.tscn` and `materials/stage.tres`, `materials/dark_metal.tres`, `materials/cyan_emissive.tres`, and `materials/magenta_emissive.tres` define dark metallic stepped stage parts and the cyan/magenta glow.
- `docs/filming_guide.md` suggests a three-quarter hero shot.
- `specs/_readme.md` routes to launch behavior only. No formal art direction or prompt record was found under `specs/design/prompts`, and the project has no raster artwork reference. `view_image` could not decode the existing SVG, so its palette and motifs were read from the SVG source.

## AI inference and open direction

The palette, metal materials, circular stage, and two-color lighting above are recorded project evidence. A simple faceted silver showcase object, a close three-quarter crop, and a restrained product-render treatment are limited inferences from the asset-showcase purpose, the scene materials, and the filming guide; no specific model or new brand symbol was implied. Formal icon art direction remains **OPEN** because the project contains no authored icon prompt or raster style reference.

## Generated asset and review

- Output: root `icon.png`, 1254×1254 pixels, opaque RGB PNG.
- Generation: one image from Codex's native built-in `image_gen` tool via `@image-gen` in the GPT-6 Luna / xhigh session. The generated PNG was copied byte-for-byte; SHA-256: `01a980dea30a5b6cb1fd4a5435a70ebd66a21eecca0820343e3f578a0dd1f592`.
- Review: the faceted object and bright concentric stage ring form the primary read, with cyan and magenta edge lighting. The bold object and ring are the intended 96–120 px read; fine reflections are secondary. No lettering or extra symbols appear.
- Godot selection: `project.godot` now points `config/icon` to `res://icon.png`; no other project setting changed.

## Exact generation prompt

```text
Use case: logo-brand
Asset type: square project icon displayed at 96–120 px; generate one 1024×1024 raster.
Primary request: Create a distinctive icon for Asset Showcase Studio, a reusable studio for presenting 3D assets.
Scene/backdrop: Full-bleed deep near-black navy cyclorama with subtle blue-violet center falloff; no frame.
Subject: A single centered abstract sculptural asset block on a compact low circular turntable: layered beveled dark gunmetal disks, a crisp bright cyan luminous ring, and a simple satin-silver faceted cube-like hero object (not any specific real asset). Add a magenta rim highlight on one side and a cool cyan key light on the other. Keep the silhouette bold and uncomplicated, recognizable at 96–120 px.
Style/medium: Polished stylized 3D product render echoing the project's Godot studio materials: brushed dark metal, precise machined edges, controlled glow, strong silhouette, restrained premium technical set.
Composition/framing: Square, close three-quarter view from slightly above; centered; stage and hero object fill most of the canvas with breathing room at the edges. Clear visual hierarchy. No camera marks, orbit arrows, HUD, or floor-plan symbols.
Lighting/mood: Dramatic studio glam, restrained bloom, not blown out; dark background with clean edge contrast.
Color palette: Navy-black #070A11 and #151C29, graphite metallic charcoal, cyan #37D8FF key, magenta #FF3EB5 rim, cool silver highlights.
Materials/textures: Smooth satin-metal platform with concentric stepped rings, subtle realistic reflections, minimal fine detail.
Text: None.
Constraints: One square image, opaque deliberate background, simple at icon scale.
Avoid: Letters, initials, numbers, slogans, labels, watermark, border, generic brand glyphs, multiple objects, busy set, or photorealistic text.
```

## Validation

`file` identifies `icon.png` as a 1254×1254 RGB PNG. Source and project copy have matching SHA-256 digests. The image was opened and visually reviewed with `view_image`.
