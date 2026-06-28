class_name BulletBase
extends Area3D

@export var speed: float = 42.0
@export var lifetime: float = 1.35
@export var team: StringName = &"neutral"
@export var damage: int = 1

var direction := Vector3(0.0, 0.0, -1.0)


func _ready() -> void:
	if team != &"neutral":
		add_to_group("%s_bullets" % String(team))


func setup(start_position: Vector3, fire_direction: Vector3) -> void:
	global_position = start_position
	direction = fire_direction.normalized()


func _process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()
