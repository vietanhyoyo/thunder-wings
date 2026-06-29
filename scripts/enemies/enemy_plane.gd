class_name EnemyPlane
extends Area3D

@export var speed: float = 3.4
@export var despawn_z: float = 24.0
@export var min_fire_interval: float = 1.4
@export var max_fire_interval: float = 3.6
@export var muzzle_offset := Vector3(0.0, 0.0, 0.42)

var _fire_timer := 0.0
var _random := RandomNumberGenerator.new()
var _bullet_manager: Node
var _explosion_manager: Node

func _ready() -> void:
	if process_mode == Node.PROCESS_MODE_DISABLED:
		return

	_random.randomize()
	add_to_group("enemies")
	area_entered.connect(_on_area_entered)
	_enable_real_shadows(self)
	_bullet_manager = get_tree().get_first_node_in_group("bullet_manager")
	_explosion_manager = get_tree().get_first_node_in_group("explosion_manager")
	_reset_fire_timer()


func _process(delta: float) -> void:
	global_position.z += speed * delta
	_fire_timer -= delta

	if _fire_timer <= 0.0:
		_fire()
		_reset_fire_timer()

	if global_position.z > despawn_z:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	if not area.is_in_group("player_bullets"):
		return

	area.queue_free()
	_explode()
	queue_free()


func _explode() -> void:
	if _explosion_manager == null:
		_explosion_manager = get_tree().get_first_node_in_group("explosion_manager")

	if _explosion_manager == null or not _explosion_manager.has_method("spawn_explosion"):
		return

	_explosion_manager.call("spawn_explosion", global_position)


func _fire() -> void:
	if _bullet_manager == null:
		_bullet_manager = get_tree().get_first_node_in_group("bullet_manager")

	if _bullet_manager == null or not _bullet_manager.has_method("spawn_enemy_red_bullet"):
		return

	_bullet_manager.call("spawn_enemy_red_bullet", global_position + muzzle_offset, Vector3(0.0, 0.0, 1.0))


func _reset_fire_timer() -> void:
	_fire_timer = _random.randf_range(min_fire_interval, max_fire_interval)


func _enable_real_shadows(node: Node) -> void:
	if node is MeshInstance3D:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	for child in node.get_children():
		_enable_real_shadows(child)
