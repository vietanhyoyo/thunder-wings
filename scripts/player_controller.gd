class_name PlayerController
extends CharacterBody3D

signal destroyed(destroy_position: Vector3)

@export var speed: float = 18.0
@export var acceleration: float = 42.0
@export var x_limit: float = 7.2
@export var z_limit: float = 14.0
@export var roll_tilt_degrees: float = 18.0
@export var pitch_tilt_degrees: float = 8.0
@export var model_yaw_offset_degrees: float = 180.0
@export var propeller_node_path: NodePath = ^"Visual/Model/Sketchfab_model/root/GLTF_SceneRootNode/fan_1"
@export var propeller_spin_speed: float = 42.0
@export var fire_cooldown: float = 0.14
@export var muzzle_offset := Vector3(0.0, 0.0, -4.2)

@onready var visual: Node3D = $Visual
@onready var propeller: Node3D = get_node_or_null(propeller_node_path) as Node3D

var _propeller_pivot: Node3D
var _fire_timer := 0.0
var _bullet_manager: Node
var _explosion_manager: Node
var _is_destroyed := false

var _virtual_actions := {
	"move_left": false,
	"move_right": false,
	"move_up": false,
	"move_down": false,
}


func _ready() -> void:
	if propeller == null:
		propeller = _find_child_node(self, "fan_1") as Node3D
	_enable_real_shadows(self)
	_create_propeller_pivot()
	_bullet_manager = get_tree().get_first_node_in_group("bullet_manager")
	_explosion_manager = get_tree().get_first_node_in_group("explosion_manager")


func _process(delta: float) -> void:
	if _propeller_pivot != null:
		_propeller_pivot.rotate_object_local(Vector3(0.0, 0.0, 1.0), propeller_spin_speed * delta)

	_fire_timer = maxf(_fire_timer - delta, 0.0)
	if Input.is_key_pressed(KEY_Z):
		_try_fire()


func set_virtual_action(action_name: String, pressed: bool) -> void:
	if _virtual_actions.has(action_name):
		_virtual_actions[action_name] = pressed


func destroy_by_enemy_bullet(bullet: Area3D) -> void:
	if _is_destroyed:
		return

	_is_destroyed = true
	if bullet != null:
		bullet.queue_free()
	_explode()
	destroyed.emit(global_position)
	queue_free()


func _physics_process(delta: float) -> void:
	var input_vector := _get_input_vector()
	var target_velocity := Vector3(input_vector.x, 0.0, input_vector.y) * speed

	velocity = velocity.move_toward(target_velocity, acceleration * delta)
	move_and_slide()
	_clamp_to_flight_area()
	_update_visual(input_vector, delta)


func _get_input_vector() -> Vector2:
	var input_vector := Vector2.ZERO

	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or _virtual_actions.move_left:
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) or _virtual_actions.move_right:
		input_vector.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W) or _virtual_actions.move_up:
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S) or _virtual_actions.move_down:
		input_vector.y += 1.0

	return input_vector.normalized()


func _clamp_to_flight_area() -> void:
	var clamped_position := global_position
	clamped_position.x = clampf(clamped_position.x, -x_limit, x_limit)
	clamped_position.z = clampf(clamped_position.z, -z_limit, z_limit)

	if clamped_position.x != global_position.x:
		velocity.x = 0.0
	if clamped_position.z != global_position.z:
		velocity.z = 0.0

	global_position = clamped_position


func _update_visual(input_vector: Vector2, delta: float) -> void:
	var target_yaw := deg_to_rad(model_yaw_offset_degrees)
	var target_roll := deg_to_rad(input_vector.x * roll_tilt_degrees)
	var target_pitch := deg_to_rad(input_vector.y * pitch_tilt_degrees)
	visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, 12.0 * delta)
	visual.rotation.z = lerpf(visual.rotation.z, target_roll, 10.0 * delta)
	visual.rotation.x = lerpf(visual.rotation.x, target_pitch, 10.0 * delta)


func _try_fire() -> void:
	if _fire_timer > 0.0:
		return

	if _bullet_manager == null:
		_bullet_manager = get_tree().get_first_node_in_group("bullet_manager")

	if _bullet_manager == null or not _bullet_manager.has_method("spawn_player_basic_bullet"):
		return

	_bullet_manager.call("spawn_player_basic_bullet", global_position + muzzle_offset, Vector3(0.0, 0.0, -1.0))
	_fire_timer = fire_cooldown


func _explode() -> void:
	if _explosion_manager == null:
		_explosion_manager = get_tree().get_first_node_in_group("explosion_manager")

	if _explosion_manager == null or not _explosion_manager.has_method("spawn_explosion"):
		return

	_explosion_manager.call("spawn_explosion", global_position)


func _create_propeller_pivot() -> void:
	if propeller == null or propeller.get_parent() == null:
		return

	var parent := propeller.get_parent() as Node3D
	if parent == null:
		return

	var center := _get_mesh_bounds_center(propeller)
	_propeller_pivot = Node3D.new()
	_propeller_pivot.name = "PropellerPivot"
	parent.add_child(_propeller_pivot)
	_propeller_pivot.global_position = center
	propeller.reparent(_propeller_pivot, true)


func _enable_real_shadows(node: Node) -> void:
	if node is MeshInstance3D:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	for child in node.get_children():
		_enable_real_shadows(child)


func _get_mesh_bounds_center(root: Node3D) -> Vector3:
	var has_bounds := false
	var global_min := Vector3.INF
	var global_max := -Vector3.INF

	for mesh_instance in _find_mesh_instances(root):
		var aabb := mesh_instance.get_aabb()
		for corner in _get_aabb_corners(aabb):
			var global_corner := mesh_instance.to_global(corner)
			global_min = global_min.min(global_corner)
			global_max = global_max.max(global_corner)
			has_bounds = true

	if has_bounds:
		return (global_min + global_max) * 0.5

	return root.global_position


func _find_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var mesh_instances: Array[MeshInstance3D] = []

	if node is MeshInstance3D:
		mesh_instances.append(node)

	for child in node.get_children():
		mesh_instances.append_array(_find_mesh_instances(child))

	return mesh_instances


func _get_aabb_corners(aabb: AABB) -> Array[Vector3]:
	var start := aabb.position
	var end := aabb.position + aabb.size
	return [
		Vector3(start.x, start.y, start.z),
		Vector3(end.x, start.y, start.z),
		Vector3(start.x, end.y, start.z),
		Vector3(end.x, end.y, start.z),
		Vector3(start.x, start.y, end.z),
		Vector3(end.x, start.y, end.z),
		Vector3(start.x, end.y, end.z),
		Vector3(end.x, end.y, end.z),
	]


func _find_child_node(node: Node, target_name: String) -> Node:
	if node.name == target_name:
		return node

	for child in node.get_children():
		var found := _find_child_node(child, target_name)
		if found != null:
			return found

	return null
