extends SceneTree
## Run through tools/run_offscreen_capture.sh with --plan/--output res:// paths.

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var plan_path := ""
	var output_path := ""
	var quality := "high"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--plan="):
			plan_path = argument.trim_prefix("--plan=")
		elif argument.begins_with("--output="):
			output_path = argument.trim_prefix("--output=")
		elif argument.begins_with("--quality="):
			quality = argument.trim_prefix("--quality=")
	if not quality in ["preview", "high", "final"] or not plan_path.begins_with("res://") or not output_path.begins_with("res://artifacts/"):
		push_error("Stills require a project plan, an artifacts output directory and quality preview/high/final")
		quit(1)
		return
	if quality == "final" and root.size != Vector2i(3840, 2160):
		push_error("Final still quality requires a 3840x2160 viewport")
		quit(1)
		return
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(plan_path))
	if not plan is Dictionary or not plan.get("shots") is Array or plan["shots"].is_empty():
		push_error("Expected a nonempty shot-list plan")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_path)) != OK:
		quit(1)
		return
	var reel: Node3D = load("res://scenes/reel_shot.tscn").instantiate()
	root.add_child(reel)
	reel.set_process(false)
	reel.configure_capture(quality)
	var records: Array[Dictionary] = []
	var index := 0
	for config: Dictionary in plan["shots"]:
		index += 1
		if not reel.load_shot(config):
			quit(1)
			return
		reel._pose(float(config.get("still_progress", 0.5)))
		for settle in range(32):
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var capture_size := image.get_size()
		if quality == "final":
			image.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
		var path := output_path.path_join("%02d.png" % index)
		if image.save_png(path + ".pending") != OK or DirAccess.rename_absolute(path + ".pending", path) != OK:
			quit(1)
			return
		records.append({"path": path, "shot": config, "capture_size": [capture_size.x, capture_size.y], "output_size": [image.get_width(), image.get_height()], "quality": quality})
		print("SHOWCASE_STILL_OK ", path)
	var manifest := FileAccess.open(output_path.path_join("stills.json"), FileAccess.WRITE)
	if manifest == null:
		push_error("Cannot save still manifest")
		quit(1)
		return
	manifest.store_string(JSON.stringify(records, "\t") + "\n")
	reel.queue_free()
	await process_frame
	quit()
