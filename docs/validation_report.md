# Validation report

## Public edition checks

- The source archive passed the static validator and all four parser guards.
- Godot 4.7.2 passed both imports and the native smoke suite. The suite covers
  visible asset fitting, mesh-line overlays and rejected capture inputs.
- Offscreen Forward+ capture produced 12-frame AVI and MP4 files at 12 FPS. The
  placeholder turntable was 640×360 and the imported OBJ fly-through was
  800×450. Both formats fully decoded at both sizes. A missing model and a
  simulated encoder failure preserved previous outputs.
- Blender 5.3 generated the default studio, rendered a hero PNG and reopened
  the `.blend` with all three cameras and the dedicated fly-through scene.

## Earlier validation

Review date: 2026-08-10

## Passed in the build environment

- All literal project `res://` dependencies resolve.
- Required studio, turntable, light, camera, asset slot, and interface nodes are
  present.
- GDScript parses with the current `tree-sitter-gdscript` grammar. This is a
  syntax-shape check, not Godot-native semantic validation.
- Regression fixtures reject comma-packed export filters and `:=` inference
  from Variant-returning Array access/removal methods.
- Blender Python and project Python parse as valid Python.
- Shell helpers pass `bash -n`.
- No external art assets or Blender add-ons are required.

## Repaired during the full-source review

- The asset-tree traversal now casts `Array.pop_back()` results to `Node`
  before typed use; bounds reuse that collector instead of duplicating the
  Variant-returning traversal.
- The mesh-line shader is a first-class `.gdshader` resource and uses a
  scale-compensated normal offset so equal-depth testing does not hide the wire
  after auto-fitting unusually large or small source assets.
- The studio uses its authored ambient color instead of selecting a missing
  Sky source.
- The presentation-mode label and help text are scene-owned and visible in the
  editor.
- The Blender set-builder return annotation matches its three returned objects.

## Local engine verification

Godot 4.7.0 passed the two-import baseline wrapper and its native scene smoke
test through the shared NVIDIA-CDI runner on 2026-08-10. Blender generation/rendering
and the smooth/mesh-line visual comparison remain separate manual gates.
