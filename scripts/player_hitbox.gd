extends Area3D

@onready var player: PlayerController = get_parent() as PlayerController


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area3D) -> void:
	if not area.is_in_group("enemy_bullets"):
		return

	if player != null:
		player.destroy_by_enemy_bullet(area)
