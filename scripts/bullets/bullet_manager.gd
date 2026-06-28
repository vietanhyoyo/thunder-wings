class_name BulletManager
extends Node3D

@export var player_basic_bullet_scene: PackedScene = preload("res://scenes/bullets/player/PlayerBasicBullet.tscn")
@export var enemy_red_bullet_scene: PackedScene = preload("res://scenes/bullets/enemy/EnemyRedBullet.tscn")


func _ready() -> void:
	add_to_group("bullet_manager")


func spawn_player_basic_bullet(start_position: Vector3, direction: Vector3) -> void:
	_spawn_bullet(player_basic_bullet_scene, start_position, direction)


func spawn_enemy_red_bullet(start_position: Vector3, direction: Vector3) -> void:
	_spawn_bullet(enemy_red_bullet_scene, start_position, direction)


func _spawn_bullet(scene: PackedScene, start_position: Vector3, direction: Vector3) -> void:
	if scene == null:
		return

	var bullet := scene.instantiate() as Area3D
	if bullet == null:
		return

	add_child(bullet)
	if bullet.has_method("setup"):
		bullet.call("setup", start_position, direction)
	else:
		bullet.global_position = start_position
		bullet.set("direction", direction.normalized())
