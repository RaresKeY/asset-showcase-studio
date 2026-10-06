extends Node3D
## Finite, frame-driven shot. Imported geometry remains uniformly scaled.
var shot: Dictionary = {}
var frame := 0
var bounds := AABB()
@onready var studio: ShowcaseStudio = $ShowcaseStudio

func _ready() -> void:
	studio.asset_slot.asset_fitted.connect(func(value: AABB) -> void: bounds = studio.asset_slot.global_transform * value)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shot="):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(argument.trim_prefix("--shot=")))
			if parsed is Dictionary:
				shot = parsed
	if shot.is_empty():
		return
	configure_capture(str(shot.get("quality", "high")))
	if not load_shot(shot):
		get_tree().quit(1)

func configure_capture(quality: String) -> void:
	studio.turntable.paused = true
	studio.orbit_camera.enabled = false
	studio.set_lighting_preset(1)
	studio.overlay.visible = false
	ShowcaseCaptureQuality.apply(get_viewport(), quality)
	var environment: Environment = studio.get_node("WorldEnvironment").environment
	environment.ssil_enabled = quality != "preview"
	environment.ssil_radius = 0.3
	environment.ssil_intensity = 0.35

func load_shot(config: Dictionary) -> bool:
	shot = config
	frame = 0
	var slot: ShowcaseAssetSlot = studio.asset_slot
	var scene: PackedScene = load(str(shot["asset"])) as PackedScene
	if scene == null:
		push_error("Reel asset cannot be loaded")
		return false
	var angles: Array = shot.get("rotation", [0, 0, 0])
	if not slot.mount_scene(scene, str(shot["asset"]), Vector3(deg_to_rad(float(angles[0])), deg_to_rad(float(angles[1])), deg_to_rad(float(angles[2]))), true):
		push_error("Reel asset root must be Node3D")
		return false
	_pose(0.0)
	return true

func _process(_delta: float) -> void:
	if shot.is_empty():
		return
	var count := maxi(2, int(shot["frames"]))
	var fps := float(count) / float(shot.get("seconds", 1))
	var moving_count := maxi(2, count - roundi(float(shot.get("hold_end", 0)) * fps))
	var progress := clampf(float(frame - 12) / float(moving_count - 1), 0.0, 1.0)
	_pose(progress * progress * (3.0 - 2.0 * progress))
	frame += 1

func _pose(progress: float) -> void:
	var orbit: ShowcaseOrbitCamera = studio.orbit_camera
	var focus: Array = shot.get("focus", [0.5, 0.5, 0.5])
	var target := bounds.position + bounds.size * Vector3(float(focus[0]), float(focus[1]), float(focus[2]))
	var yaw := lerpf(float(shot.get("yaw", 25)), float(shot.get("yaw_end", 45)), progress)
	var pitch := float(shot.get("pitch", -15))
	var radius := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z)) * 0.5
	var distance := radius / tan(deg_to_rad(orbit.camera.fov * 0.5)) * float(shot.get("distance", 1.45))
	orbit.apply_recording_pose(target, yaw, pitch, distance)
