class_name ExplosionEffect
extends Node3D

@export var lifetime: float = 0.55
@export var start_scale: float = 0.25
@export var end_scale: float = 2.8

@onready var sprite: Sprite3D = get_node_or_null("Sprite") as Sprite3D

var _elapsed := 0.0
var _sprite_modulate := Color.WHITE


func _ready() -> void:
	if sprite != null:
		_sprite_modulate = sprite.modulate
		sprite.rotation_degrees.z = randf_range(-16.0, 16.0)

	scale = Vector3.ONE * start_scale


func _process(delta: float) -> void:
	_elapsed += delta
	var progress := clampf(_elapsed / lifetime, 0.0, 1.0)
	var fade := 1.0 - progress

	scale = Vector3.ONE * lerpf(start_scale, end_scale, progress)
	_set_sprite_alpha(fade)

	if progress >= 1.0:
		queue_free()


func _set_sprite_alpha(alpha: float) -> void:
	if sprite == null:
		return

	var color := _sprite_modulate
	color.a *= alpha
	sprite.modulate = color
