extends MeshInstance3D
## One static curved backdrop surrounds the orbit, without a floor/sky seam.

func _ready() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [Vector2(20.0, -0.2)]
	var normals: Array[Vector2] = [Vector2(0.0, 1.0)]
	for step in range(1, 33):
		var angle := PI * 0.5 * float(step) / 32.0
		profile.append(Vector2(20.0 + 4.0 * sin(angle), -0.2 + 4.0 * (1.0 - cos(angle))))
		normals.append(Vector2(-sin(angle), cos(angle)))
	profile.append(Vector2(24.0, 16.0))
	normals.append(Vector2(-1.0, 0.0))
	for segment in range(96):
		var angle_a := TAU * float(segment) / 96.0
		var angle_b := TAU * float(segment + 1) / 96.0
		_add_vertex(surface, Vector2(0.0, -0.2), Vector2(0.0, 1.0), angle_a)
		_add_vertex(surface, profile[0], normals[0], angle_a)
		_add_vertex(surface, profile[0], normals[0], angle_b)
		for row in range(profile.size() - 1):
			# Clockwise winding faces inward; analytic normals keep the sweep smooth.
			_add_vertex(surface, profile[row], normals[row], angle_a)
			_add_vertex(surface, profile[row + 1], normals[row + 1], angle_a)
			_add_vertex(surface, profile[row + 1], normals[row + 1], angle_b)
			_add_vertex(surface, profile[row], normals[row], angle_a)
			_add_vertex(surface, profile[row + 1], normals[row + 1], angle_b)
			_add_vertex(surface, profile[row], normals[row], angle_b)
	surface.index()
	mesh = surface.commit()

func _add_vertex(surface: SurfaceTool, point: Vector2, normal: Vector2, angle: float) -> void:
	var radial := Vector3(cos(angle), 0.0, sin(angle))
	surface.set_normal(radial * normal.x + Vector3.UP * normal.y)
	surface.add_vertex(radial * point.x + Vector3.UP * point.y)
