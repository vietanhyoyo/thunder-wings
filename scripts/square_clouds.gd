extends Node3D

@export var cloud_count: int = 7
@export var scroll_speed: float = 6.5
@export var x_range: float = 12.0
@export var z_start: float = -30.0
@export var z_end: float = 30.0
@export var cloud_y: float = 1.15

var _clouds: Array[Node3D] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	_create_clouds()


func _process(delta: float) -> void:
	for cloud in _clouds:
		cloud.position.z += scroll_speed * delta

		if cloud.position.z > z_end:
			_reset_cloud(cloud, true)


func _create_clouds() -> void:
	var material := _rounded_rect_material(Color(0.92, 0.96, 1.0, 1.0), 0.24)

	for index in cloud_count:
		var cloud := Node3D.new()
		cloud.name = "SquareCloud%02d" % index
		add_child(cloud)
		_clouds.append(cloud)

		var tile_count := _random.randi_range(4, 7)
		for tile_index in tile_count:
			var tile := MeshInstance3D.new()
			tile.name = "Tile%02d" % tile_index

			var mesh := PlaneMesh.new()
			var size := _random.randf_range(1.1, 2.4)
			mesh.size = Vector2(size, size)
			mesh.material = material
			tile.mesh = mesh
			tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			tile.position = Vector3(
				_random.randf_range(-2.6, 2.6),
				0.0,
				_random.randf_range(-1.8, 1.8)
			)
			cloud.add_child(tile)

		_reset_cloud(cloud, false)


func _reset_cloud(cloud: Node3D, from_top: bool) -> void:
	cloud.position = Vector3(
		_random.randf_range(-x_range, x_range),
		cloud_y,
		z_start if from_top else _random.randf_range(z_start, z_end)
	)
	cloud.rotation.y = _random.randf_range(-0.2, 0.2)
	cloud.scale = Vector3.ONE * _random.randf_range(0.85, 1.35)


func _rounded_rect_material(color: Color, radius: float) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;

uniform vec4 tile_color : source_color = vec4(1.0);
uniform float corner_radius = 0.24;

void fragment() {
	vec2 p = abs(UV - vec2(0.5));
	vec2 b = vec2(0.5 - corner_radius);
	float d = length(max(p - b, vec2(0.0))) - corner_radius;
	float alpha = tile_color.a * (1.0 - smoothstep(-0.018, 0.018, d));

	ALBEDO = tile_color.rgb;
	ROUGHNESS = 0.64;
	ALPHA = alpha;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
"""

	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tile_color", color)
	material.set_shader_parameter("corner_radius", radius)
	return material
