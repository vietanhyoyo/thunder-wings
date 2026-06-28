extends Node3D

@export var island_count: int = 6
@export var scroll_speed: float = 4.4
@export var x_range: float = 13.5
@export var z_start: float = -34.0
@export var z_end: float = 34.0
@export var island_y: float = -1.64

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
	var sand_material := _material(Color(0.93, 0.76, 0.36, 1.0), 0.72)
	var grass_material := _material(Color(0.16, 0.58, 0.18, 1.0), 0.86)

	for index in island_count:
		var island := Node3D.new()
		island.name = "Island%02d" % index
		add_child(island)
		_islands.append(island)

		var seed := _random.randi()
		var radius := _random.randf_range(1.4, 3.1)
		var stretch := Vector2(_random.randf_range(0.8, 1.6), _random.randf_range(0.65, 1.25))

		var sand := _blob_mesh_instance("Sand", sand_material, radius, stretch, seed, 0.30)
		var grass := _blob_mesh_instance("Grass", grass_material, radius * _random.randf_range(0.48, 0.64), stretch * 0.88, seed + 71, 0.22)
		grass.position.y = 0.012

		island.add_child(sand)
		island.add_child(grass)
		_reset_island(island, false)


func _blob_mesh_instance(node_name: String, material: Material, radius: float, stretch: Vector2, seed: int, jitter: float) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = _blob_mesh(radius, stretch, seed, jitter)
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh_instance


func _blob_mesh(radius: float, stretch: Vector2, seed: int, jitter: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	var segments := 22
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	vertices.append(Vector3.ZERO)
	normals.append(Vector3.UP)
	uvs.append(Vector2(0.5, 0.5))

	for index in segments:
		var angle := TAU * float(index) / float(segments)
		var wobble := 1.0 + rng.randf_range(-jitter, jitter)
		var x := cos(angle) * radius * stretch.x * wobble
		var z := sin(angle) * radius * stretch.y * wobble
		vertices.append(Vector3(x, 0.0, z))
		normals.append(Vector3.UP)
		uvs.append(Vector2(0.5 + cos(angle) * 0.5, 0.5 + sin(angle) * 0.5))

	for index in segments:
		indices.append(0)
		indices.append(index + 1)
		indices.append(1 if index == segments - 1 else index + 2)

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
	island.scale = Vector3.ONE * _random.randf_range(0.75, 1.35)


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
