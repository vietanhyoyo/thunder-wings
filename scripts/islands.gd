extends Node3D

@export var island_count: int = 5
@export var scroll_speed: float = 3.8
@export var x_range: float = 12.5
@export var z_start: float = -36.0
@export var z_end: float = 36.0
@export var island_y: float = -1.72

var _islands: Array[Node3D] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	_create_islands()


func _process(delta: float) -> void:
	for island in _islands:
		island.position.z += scroll_speed * delta

		if island.position.z > z_end:
			_reset_island(island, true)


func _create_islands() -> void:
	var sand_material := _material(Color(0.96, 0.66, 0.32, 1.0), 0.78)
	var beach_material := _material(Color(1.0, 0.82, 0.52, 1.0), 0.72)
	var grass_material := _material(Color(0.47, 0.78, 0.24, 1.0), 0.68)
	var path_material := _material(Color(1.0, 0.82, 0.55, 1.0), 0.82)
	var pond_material := _material(Color(0.27, 0.58, 0.93, 1.0), 0.36)
	var trunk_material := _material(Color(0.74, 0.36, 0.18, 1.0), 0.72)
	var leaf_material := _material(Color(0.22, 0.70, 0.42, 1.0), 0.78)
	var rock_material := _material(Color(0.47, 0.49, 0.52, 1.0), 0.86)

	for index in island_count:
		var island := Node3D.new()
		island.name = "Island%02d" % index
		add_child(island)
		_islands.append(island)

		var seed := _random.randi()
		var rng := RandomNumberGenerator.new()
		rng.seed = seed

		var radius := rng.randf_range(2.6, 4.2)
		var stretch := Vector2(rng.randf_range(0.88, 1.42), rng.randf_range(0.72, 1.12))
		var points := _blob_points(24, radius, stretch, rng, 0.18)

		var base := MeshInstance3D.new()
		base.name = "SandBase"
		base.mesh = _extruded_blob_mesh(points, 0.0, 0.58)
		base.material_override = sand_material
		base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		island.add_child(base)

		var beach := MeshInstance3D.new()
		beach.name = "Beach"
		beach.mesh = _flat_blob_mesh(_scaled_points(points, 0.96), 0.62)
		beach.material_override = beach_material
		beach.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(beach)

		var grass := MeshInstance3D.new()
		grass.name = "GrassTop"
		grass.mesh = _flat_blob_mesh(_scaled_points(points, 0.78), 0.66)
		grass.material_override = grass_material
		grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(grass)

		_add_path(island, path_material, rng)
		_add_pond(island, pond_material, rng)
		_add_tree(island, trunk_material, leaf_material, rng)
		_add_rocks(island, rock_material, rng)
		_add_grass_spots(island, grass_material, rng)
		_reset_island(island, false)


func _add_path(parent: Node3D, material: Material, rng: RandomNumberGenerator) -> void:
	var path := Node3D.new()
	path.name = "SandPath"
	parent.add_child(path)

	_add_path_strip(path, material, Vector3(-2.0, 0.69, -0.35), Vector2(4.4, 0.56), rng.randf_range(-0.28, 0.18))
	_add_path_strip(path, material, Vector3(0.85, 0.70, 0.95), Vector2(0.62, 3.6), rng.randf_range(-0.22, 0.24))
	_add_path_strip(path, material, Vector3(1.7, 0.71, -0.85), Vector2(2.8, 0.52), rng.randf_range(0.45, 0.82))


func _add_path_strip(parent: Node3D, material: Material, position: Vector3, size: Vector2, rotation_y: float) -> void:
	var strip := MeshInstance3D.new()
	strip.name = "PathStrip"
	var mesh := PlaneMesh.new()
	mesh.size = size
	strip.mesh = mesh
	strip.material_override = material
	strip.position = position
	strip.rotation.y = rotation_y
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(strip)


func _add_pond(parent: Node3D, material: Material, rng: RandomNumberGenerator) -> void:
	var pond := MeshInstance3D.new()
	pond.name = "Pond"
	var points := _blob_points(18, rng.randf_range(0.78, 1.15), Vector2(1.25, 0.78), rng, 0.24)
	pond.mesh = _flat_blob_mesh(points, 0.725)
	pond.material_override = material
	pond.position = Vector3(rng.randf_range(-0.9, 0.65), 0.0, rng.randf_range(0.9, 1.55))
	pond.rotation.y = rng.randf_range(0.0, TAU)
	pond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(pond)


func _add_tree(parent: Node3D, trunk_material: Material, leaf_material: Material, rng: RandomNumberGenerator) -> void:
	var tree := Node3D.new()
	tree.name = "Tree"
	tree.position = Vector3(rng.randf_range(-1.9, -0.6), 0.72, rng.randf_range(-1.15, -0.35))
	parent.add_child(tree)

	var trunk := MeshInstance3D.new()
	trunk.name = "Trunk"
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 0.78
	trunk_mesh.radial_segments = 8
	trunk.mesh = trunk_mesh
	trunk.material_override = trunk_material
	trunk.position.y = 0.38
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	tree.add_child(trunk)

	for index in 5:
		var leaves := MeshInstance3D.new()
		leaves.name = "Leaves%02d" % index
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = 0.48
		leaf_mesh.height = 0.78
		leaf_mesh.radial_segments = 12
		leaf_mesh.rings = 6
		leaves.mesh = leaf_mesh
		leaves.material_override = leaf_material
		var angle := TAU * float(index) / 5.0
		leaves.position = Vector3(cos(angle) * 0.34, 0.88 + (0.18 if index == 0 else 0.0), sin(angle) * 0.30)
		leaves.scale = Vector3(1.18, 0.74, 1.08)
		leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		tree.add_child(leaves)


func _add_rocks(parent: Node3D, material: Material, rng: RandomNumberGenerator) -> void:
	var rocks := Node3D.new()
	rocks.name = "Rocks"
	rocks.position = Vector3(rng.randf_range(1.0, 2.0), 0.76, rng.randf_range(-1.35, -0.45))
	parent.add_child(rocks)

	for index in 3:
		var rock := MeshInstance3D.new()
		rock.name = "Rock%02d" % index
		var mesh := BoxMesh.new()
		mesh.size = Vector3(rng.randf_range(0.46, 0.82), rng.randf_range(0.55, 1.15), rng.randf_range(0.46, 0.86))
		rock.mesh = mesh
		rock.material_override = material
		rock.position = Vector3(index * 0.46 - 0.42, mesh.size.y * 0.5, rng.randf_range(-0.28, 0.28))
		rock.rotation.y = rng.randf_range(0.0, TAU)
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		rocks.add_child(rock)


func _add_grass_spots(parent: Node3D, material: Material, rng: RandomNumberGenerator) -> void:
	for index in 3:
		var spot := MeshInstance3D.new()
		spot.name = "GrassSpot%02d" % index
		var points := _blob_points(12, rng.randf_range(0.32, 0.58), Vector2(rng.randf_range(1.2, 1.8), rng.randf_range(0.55, 0.85)), rng, 0.18)
		spot.mesh = _flat_blob_mesh(points, 0.735)
		spot.material_override = material
		spot.position = Vector3(rng.randf_range(-2.15, 2.15), 0.0, rng.randf_range(-1.9, 1.9))
		spot.scale = Vector3.ONE * 0.82
		spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(spot)


func _blob_points(segments: int, radius: float, stretch: Vector2, rng: RandomNumberGenerator, jitter: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in segments:
		var angle := TAU * float(index) / float(segments)
		var wobble := 1.0 + rng.randf_range(-jitter, jitter)
		points.append(Vector2(cos(angle) * radius * stretch.x * wobble, sin(angle) * radius * stretch.y * wobble))
	return points


func _scaled_points(points: PackedVector2Array, scale: float) -> PackedVector2Array:
	var scaled := PackedVector2Array()
	for point in points:
		scaled.append(point * scale)
	return scaled


func _flat_blob_mesh(points: PackedVector2Array, y: float) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var segments := points.size()

	vertices.append(Vector3(0.0, y, 0.0))
	normals.append(Vector3.UP)
	uvs.append(Vector2(0.5, 0.5))

	for point in points:
		vertices.append(Vector3(point.x, y, point.y))
		normals.append(Vector3.UP)
		uvs.append(Vector2(0.5 + point.x * 0.08, 0.5 + point.y * 0.08))

	for index in segments:
		indices.append(0)
		indices.append(index + 1)
		indices.append(1 if index == segments - 1 else index + 2)

	return _array_mesh(vertices, normals, uvs, indices)


func _extruded_blob_mesh(points: PackedVector2Array, bottom_y: float, top_y: float) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var segments := points.size()

	vertices.append(Vector3(0.0, top_y, 0.0))
	normals.append(Vector3.UP)
	uvs.append(Vector2(0.5, 0.5))

	for point in points:
		vertices.append(Vector3(point.x, top_y, point.y))
		normals.append(Vector3.UP)
		uvs.append(Vector2(0.5 + point.x * 0.08, 0.5 + point.y * 0.08))

	var bottom_center_index := vertices.size()
	vertices.append(Vector3(0.0, bottom_y, 0.0))
	normals.append(Vector3.DOWN)
	uvs.append(Vector2(0.5, 0.5))

	for point in points:
		vertices.append(Vector3(point.x, bottom_y, point.y))
		normals.append(Vector3.DOWN)
		uvs.append(Vector2(0.5 + point.x * 0.08, 0.5 + point.y * 0.08))

	for index in segments:
		var next := 1 if index == segments - 1 else index + 2
		indices.append(0)
		indices.append(index + 1)
		indices.append(next)

		indices.append(bottom_center_index)
		indices.append(bottom_center_index + (next - 1))
		indices.append(bottom_center_index + index + 1)

		var top_a := index + 1
		var top_b := next
		var bottom_a := bottom_center_index + index + 1
		var bottom_b := bottom_center_index + (next - 1)
		indices.append(top_a)
		indices.append(bottom_a)
		indices.append(top_b)
		indices.append(top_b)
		indices.append(bottom_a)
		indices.append(bottom_b)

	return _array_mesh(vertices, normals, uvs, indices)


func _array_mesh(vertices: PackedVector3Array, normals: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _reset_island(island: Node3D, from_top: bool) -> void:
	island.position = Vector3(
		_random.randf_range(-x_range, x_range),
		island_y,
		z_start if from_top else _random.randf_range(z_start, z_end)
	)
	island.rotation.y = _random.randf_range(0.0, TAU)
	island.scale = Vector3.ONE * _random.randf_range(0.72, 1.08)


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
