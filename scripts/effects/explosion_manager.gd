class_name ExplosionManager
extends Node3D

@export var explosion_scene: PackedScene = preload("res://scenes/effects/Explosion.tscn")


func _ready() -> void:
	add_to_group("explosion_manager")


func spawn_explosion(explosion_position: Vector3) -> void:
	if explosion_scene == null:
		return

	var explosion := explosion_scene.instantiate() as Node3D
	if explosion == null:
		return

	add_child(explosion)
	explosion.global_position = explosion_position
