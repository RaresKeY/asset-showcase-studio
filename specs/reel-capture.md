# Finite shot-list capture

`tools/render_showcase_reel.py PLAN OUTPUT_DIRECTORY` records `scenes/reel_shot.tscn` with a JSON plan. The output directory must be inside this checkout. The plan owns `fps` (1–120) and an ordered `shots` array. Each shot owns an imported `res://` asset URI, `seconds`, `title` and optional `subtitle`. Optional camera values are `yaw`, `yaw_end`, `pitch`, `distance` (bounding-radius framing factor), normalized `focus` coordinates and static asset `rotation` in degrees. Presentation rotations are applied before uniform fitting; they do not change assembly proportions.

The recorder imports with the prepared Godot 4.7 managed image and films through Gamescope headless with hardware rendering and Dummy audio. Motion uses frame indices, independent of elapsed host time; twelve settled frames are trimmed from each shot. The existing studio owns the stage, camera and neutral softbox lighting. The studio window opens at its authored 1920×1080 size. Interactive shortcuts and turntable controls remain available in the normal studio.

Each shot writes a temporary AVI, immediately encodes a silent H.264 MP4, then deletes that AVI. The final concatenation produces `pc_components_clean.mp4`, `captions.srt`, and captioned `pc_components_devlog.mp4`. Per-shot logs, JSON inputs and a manifest with asset SHA-256 hashes, capture settings and source commit stay with delivery. Source-save model packs and captures are ignored, reproducible snapshots; do not commit `.godot/` cache. Filming fails on missing hardware device evidence or script errors. Inspect representative frames and the resulting metadata before delivery.

The generic recorder uses native Godot imports. Model interchange materials are only as exact as their source exporter; this workflow does not establish game shader equivalence. Asset owners supply their own shot lists and retain import provenance with local capture manifests.

Offscreen runs keep project-scoped Godot user data and shader caches in ignored `artifacts/local_journal/offscreen_user_data/`, avoiding repeated shader compilation between component shots. User desktop application data remains separate.

`--only N` is repeatable and regenerates selected one-based shots. Other clips are reused only when their saved recipe and source asset hash match the current plan; final concatenation/captions are rebuilt. This allows focused section updates after component tasks without re-recording the full reel.

`--assemble-only` rebuilds delivery from matching filmed geometry without re-recording. Caption-only changes are allowed during reuse. `captions.ass` uses explicit 1920×1080 coordinates with a 42 px heading and 24 px detail, 48 px top/left margins and short fades; SRT is retained for external editors. Capture checkpoints preserve completed clip provenance if a later shot fails.

Encoding uses H.264 CRF 18, medium preset and four CPU threads for preview/high quality. Final quality records at 4K, downsamples to 1080p and uses CRF 16/slow. CLI `--quality` overrides the plan's optional quality field; default is high. Successful runs retire numbered shot outputs beyond the current plan length; other folder contents are preserved. Assembly-only editing skips the Godot import/capture stage.

Every successful edit automatically replaces `review_NN.png` at native resolution, `poster.png` and `contact_sheet.png` from the finished captioned video. The manifest includes delivery SHA-256, codec, pixel format, size and frame count. A shortened plan retires its superseded review frames, so selected-section regeneration cannot retain old screenshot proof as current.

## Shadow and highlight presentation

Neutral illumination uses three area softboxes, local contact AO (0.25 m at the fitted stage scale), and restrained neutral ambient illumination. Key and rim cast soft geometric shadows; the weaker fill exposes shaded details. Neutral bloom is disabled so polished metal highlights retain shape. The PC yaw recipe remains owned by its project.

Each captured shot records an appearance digest of the studio scenes, scripts, materials, shaders, recorder and project settings. The recipe also records effective quality and capture resolution. Selective/assembly-only reuse rejects footage with a different digest or recipe, preventing lighting/quality changes from silently retaining old frames.

Neutral presentation uses reflection-only rectangular softboxes in its sky cubemap and a separate quiet visible background. The local room probe is disabled for that preset so its black walls do not make metallic faces disappear. Cyan/magenta presentation retains the room probe, original stage materials and architectural backdrop. See [render quality](render-quality.md) and [Godot's reflection-source contract](https://docs.godotengine.org/en/stable/classes/class_environment.html#enum-environment-reflectionsource).

Shot recipes optionally specify `hold_end` in seconds. The orbit reaches its endpoint before that final hold, retaining total planned duration and frame count. The PC plan uses ten-second rear-to-open-side reveals with a two-second final hold.
