extends Node3D

const BUTTON_SIZE := 78.0
const BUTTON_GAP := 10.0

@export var player_scene: PackedScene = preload("res://scenes/player/Player.tscn")
@export var respawn_delay: float = 5.0
@export var player_spawn_position := Vector3(0.0, 10.489118, 0.0)

@onready var player: PlayerController = get_node_or_null("Player") as PlayerController

var _pressed_actions: Array[String] = []
var _respawning := false
var _respawn_canvas: CanvasLayer
var _respawn_label: Label


func _ready() -> void:
	_create_respawn_countdown()
	if player != null:
		player_spawn_position = player.global_position
		_setup_player(player)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		for action_name in _pressed_actions:
			if player != null:
				player.set_virtual_action(action_name, false)
		_pressed_actions.clear()


func _create_touch_controls() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "Controls"
	add_child(canvas)

	var root := Control.new()
	root.name = "TouchControls"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)

	var pad := Control.new()
	pad.name = "ArrowPad"
	pad.anchor_left = 0.0
	pad.anchor_top = 1.0
	pad.anchor_right = 0.0
	pad.anchor_bottom = 1.0
	pad.offset_left = 28.0
	pad.offset_top = -((BUTTON_SIZE * 3.0) + (BUTTON_GAP * 2.0) + 28.0)
	pad.offset_right = (BUTTON_SIZE * 3.0) + (BUTTON_GAP * 2.0) + 28.0
	pad.offset_bottom = -28.0
	root.add_child(pad)

	_add_button(pad, "^", "move_up", Vector2(BUTTON_SIZE + BUTTON_GAP, 0.0))
	_add_button(pad, "<", "move_left", Vector2(0.0, BUTTON_SIZE + BUTTON_GAP))
	_add_button(pad, ">", "move_right", Vector2((BUTTON_SIZE + BUTTON_GAP) * 2.0, BUTTON_SIZE + BUTTON_GAP))
	_add_button(pad, "v", "move_down", Vector2(BUTTON_SIZE + BUTTON_GAP, (BUTTON_SIZE + BUTTON_GAP) * 2.0))


func _add_button(parent: Control, label: String, action_name: String, position: Vector2) -> void:
	var button := Button.new()
	button.text = label
	button.position = position
	button.size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	button.custom_minimum_size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 30)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.06, 0.09, 0.12, 0.68)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.10, 0.15, 0.20, 0.78)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.14, 0.23, 0.30, 0.88)))
	button.add_theme_color_override("font_color", Color(0.90, 0.97, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	parent.add_child(button)

	button.button_down.connect(func() -> void:
		_set_action_pressed(action_name, true)
	)
	button.button_up.connect(func() -> void:
		_set_action_pressed(action_name, false)
	)


func _set_action_pressed(action_name: String, pressed: bool) -> void:
	if player != null:
		player.set_virtual_action(action_name, pressed)

	if pressed:
		if not _pressed_actions.has(action_name):
			_pressed_actions.append(action_name)
	else:
		_pressed_actions.erase(action_name)


func _setup_player(new_player: PlayerController) -> void:
	player = new_player
	if not player.destroyed.is_connected(_on_player_destroyed):
		player.destroyed.connect(_on_player_destroyed)


func _on_player_destroyed(_destroy_position: Vector3) -> void:
	player = null
	_pressed_actions.clear()
	_respawn_player_after_delay()


func _respawn_player_after_delay() -> void:
	if _respawning:
		return

	_respawning = true
	var remaining := ceili(respawn_delay)
	while remaining > 0:
		_show_respawn_countdown(remaining)
		await get_tree().create_timer(1.0).timeout
		remaining -= 1

	_hide_respawn_countdown()
	_respawning = false
	_spawn_player()


func _spawn_player() -> void:
	if player != null or player_scene == null:
		return

	var new_player := player_scene.instantiate() as PlayerController
	if new_player == null:
		return

	new_player.name = "Player"
	add_child(new_player)
	new_player.global_position = player_spawn_position
	_setup_player(new_player)


func _create_respawn_countdown() -> void:
	_respawn_canvas = CanvasLayer.new()
	_respawn_canvas.name = "RespawnCountdown"
	_respawn_canvas.layer = 20
	add_child(_respawn_canvas)

	_respawn_label = Label.new()
	_respawn_label.name = "CountdownLabel"
	_respawn_label.visible = false
	_respawn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_respawn_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_respawn_label.set_anchors_preset(Control.PRESET_CENTER)
	_respawn_label.offset_left = -180.0
	_respawn_label.offset_top = -36.0
	_respawn_label.offset_right = 180.0
	_respawn_label.offset_bottom = 36.0
	_respawn_label.add_theme_font_size_override("font_size", 34)
	_respawn_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.65, 1.0))
	_respawn_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_respawn_label.add_theme_constant_override("shadow_offset_x", 2)
	_respawn_label.add_theme_constant_override("shadow_offset_y", 2)
	_respawn_canvas.add_child(_respawn_label)


func _show_respawn_countdown(seconds_left: int) -> void:
	if _respawn_label == null:
		return

	_respawn_label.text = "Hoi sinh sau %d" % seconds_left
	_respawn_label.visible = true


func _hide_respawn_countdown() -> void:
	if _respawn_label != null:
		_respawn_label.visible = false


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.50, 0.82, 1.0, 0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	return style
