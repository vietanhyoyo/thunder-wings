extends Node3D

@export var line_count: int = 34
@export var scroll_speed: float = 24.0
@export var x_range: float = 15.0
@export var z_start: float = -28.0
@export var z_end: float = 28.0
@export var line_y: float = -1.72

var _lines: Array[MeshInstance3D] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	_create_lines()


func _process(delta: float) -> void:
	for line in _lines:
		line.position.z += scroll_speed * delta

		if line.position.z > z_end:
			_reset_line(line, true)


func _create_lines() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.0, 0.20, 0.48, 0.1)
	material.emission_enabled = true
	material.emission = Color(0.0, 0.16, 0.38, 1.0)
	material.emission_energy_multiplier = 0.08
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for index in line_count:
		var line := MeshInstance3D.new()
		line.name = "SpeedLine%02d" % index

		var mesh := PlaneMesh.new()
		mesh.size = Vector2(_random.randf_range(0.045, 0.12), _random.randf_range(2.2, 5.8))
		mesh.material = material
		line.mesh = mesh
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		add_child(line)
		_lines.append(line)
		_reset_line(line, false)


func _reset_line(line: MeshInstance3D, from_top: bool) -> void:
	line.position = Vector3(
		_random.randf_range(-x_range, x_range),
		line_y,
		z_start if from_top else _random.randf_range(z_start, z_end)
	)
