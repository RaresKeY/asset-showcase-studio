# Launch and capture

`project.godot` starts `scenes/showcase_studio.tscn` with its bundled procedural
placeholder. The studio accepts Godot-imported GLB, GLTF, OBJ and 3D scenes.
`ShowcaseAssetSlot` fits the combined bounds of visible mesh instances to the
stage height and diameter and grounds the lowest point on the turntable.

Open the project in Godot, or use `play.sh` from Bash. The launcher accepts
`GODOT_BIN` or finds `godot4` or `godot` on `PATH`. It requires Godot 4.7 or a newer
4.x release, runs a headless import before launch, and forwards Godot arguments
and user arguments such as `-- --asset=res://assets/showcase/model.glb`.
`--check` verifies the installed engine version without importing the project.
`--mute` selects Godot's Dummy audio driver.

`tools/render_godot_movie.sh` shares the launcher and records a fixed number of
frames from the turntable or fly-through scene. It sets the requested pixel size
in a temporary project settings copy that shares the original assets and imports.
It accepts a project asset path or uses the placeholder and retains the AVI
master. If FFmpeg is available, it also writes an H.264 MP4. Relative movie paths
resolve from the project root. A failed asset load or encode preserves any
existing recordings at the destination.

Run `python3 tools/validate_project.py`, `python3 tools/test_static_guards.py`
and `./tools/validate_godot.sh` from a source-only checkout. The native wrapper
imports twice and verifies scene loading, turntable motion, mesh-line overlays,
visible-mesh fitting and rejection of an unsupported capture asset.
