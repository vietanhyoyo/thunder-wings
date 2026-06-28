class_name EnemyManager
extends Node3D

@export var enemy_scene: PackedScene = preload("res://scenes/enemies/EnemyPlane.tscn")
@export var spawn_interval: float = 10.0
@export var spawn_x_range: float = 6.4
@export var spawn_y: float = 10.489118
@export var spawn_z: float = -18.0

var _spawn_timer := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()
	add_to_group("enemy_manager")
	_spawn_enemy()
	_spawn_timer = spawn_interval


func _process(delta: float) -> void:
	_spawn_timer -= delta

	if _spawn_timer <= 0.0:
		_spawn_enemy()
		_spawn_timer += spawn_interval


func _spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy := enemy_scene.instantiate() as Node3D
	if enemy == null:
		return

	add_child(enemy)
	enemy.global_position = Vector3(
		_random.randf_range(-spawn_x_range, spawn_x_range),
		spawn_y,
		spawn_z
	)
