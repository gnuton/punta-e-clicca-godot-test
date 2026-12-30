extends Node2D

const FLOOR_MIN := Vector2(40.0, 220.0)
const FLOOR_MAX := Vector2(600.0, 320.0)

@onready var player: Node2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var door_hotspot: Hotspot = $DoorHotspot

func _ready() -> void:
	var door_shape := RectangleShape2D.new()
	door_shape.size = Vector2(44, 96)
	var door_collision := door_hotspot.get_node("CollisionShape2D") as CollisionShape2D
	door_collision.shape = door_shape

	for node in get_tree().get_nodes_in_group("hotspots"):
		if node is Hotspot:
			node.hotspot_clicked.connect(_on_hotspot_clicked)
	# Also connect hotspots that may not be in the group.
	for child in get_children():
		_connect_hotspot_recursive(child)
	player.arrived.connect(_on_player_arrived)
	hud.set_hover("Left click to interact. Right click to examine. Esc to menu.")

func _connect_hotspot_recursive(node: Node) -> void:
	if node is Hotspot:
		if not node.hotspot_clicked.is_connected(_on_hotspot_clicked):
			node.hotspot_clicked.connect(_on_hotspot_clicked)
	for child in node.get_children():
		_connect_hotspot_recursive(child)

func _unhandled_input(event: InputEvent) -> void:
	if get_viewport().gui_get_hovered_control() != null:
		return
	if event.is_action_pressed("interact"):
		var target := _clamped_mouse_target()
		hud.set_hover("Walking...")
		player.walk_to(target)
	elif event.is_action_pressed("examine"):
		hud.set_hover("Nothing interesting.")

func _on_hotspot_clicked(hotspot: Hotspot, button_index: int) -> void:
	if get_viewport().gui_get_hovered_control() != null:
		return
	get_viewport().set_input_as_handled()
	var target := hotspot.interaction_point.global_position
	target = _clamp_to_floor(target)
	if button_index == MOUSE_BUTTON_RIGHT:
		hud.set_hover("Walking...")
		player.walk_to(target, func() -> void:
			if is_instance_valid(hotspot):
				GameState.show_line(hotspot.examine_text)
		)
	elif button_index == MOUSE_BUTTON_LEFT:
		var active_item := Inventory.active_item
		hud.set_hover("Walking...")
		player.walk_to(target, func() -> void:
			if is_instance_valid(hotspot):
				hotspot.run_action(player, active_item)
		)

func _on_player_arrived() -> void:
	# Keep last line shown by actions; only clear generic walking text.
	if hud.hover_label.text == "Walking...":
		hud.set_hover("Left click to interact. Right click to examine. Esc to menu.")

func _clamped_mouse_target() -> Vector2:
	var target := get_global_mouse_position()
	return _clamp_to_floor(target)

func _clamp_to_floor(target: Vector2) -> Vector2:
	target.x = clampf(target.x, FLOOR_MIN.x, FLOOR_MAX.x)
	target.y = clampf(target.y, FLOOR_MIN.y, FLOOR_MAX.y)
	return target
