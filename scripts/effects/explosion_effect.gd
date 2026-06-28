class_name ExplosionEffect
extends Node3D

@export var lifetime: float = 0.55
@export var start_scale: float = 0.25
@export var end_scale: float = 2.8

@onready var core: MeshInstance3D = $Core
@onready var ring: MeshInstance3D = $Ring
@onready var flash: OmniLight3D = $Flash

var _elapsed := 0.0
var _core_material: StandardMaterial3D
var _ring_material: StandardMaterial3D


func _ready() -> void:
	_core_material = core.material_override.duplicate() as StandardMaterial3D
	_ring_material = ring.material_override.duplicate() as StandardMaterial3D
	core.material_override = _core_material
	ring.material_override = _ring_material
	scale = Vector3.ONE * start_scale


func _process(delta: float) -> void:
	_elapsed += delta
	var progress := clampf(_elapsed / lifetime, 0.0, 1.0)
	var fade := 1.0 - progress

	scale = Vector3.ONE * lerpf(start_scale, end_scale, progress)
	_set_alpha(_core_material, fade)
	_set_alpha(_ring_material, fade * 0.8)
	flash.light_energy = 3.2 * fade

	if progress >= 1.0:
		queue_free()


func _set_alpha(material: StandardMaterial3D, alpha: float) -> void:
	var color := material.albedo_color
	color.a = alpha
	material.albedo_color = color
