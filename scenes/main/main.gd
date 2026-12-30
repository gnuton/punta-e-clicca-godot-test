extends Node2D

const START_ROOM := "res://scenes/rooms/room.tscn"

@onready var room_container: Node2D = $RoomContainer

func _ready() -> void:
	_load_room(START_ROOM)

func _load_room(path: String) -> void:
	for child in room_container.get_children():
		child.queue_free()
	var room_scene := load(path) as PackedScene
	if room_scene:
		var room := room_scene.instantiate()
		room_container.add_child(room)
		GameState.current_room = path
	else:
		push_error("Could not load room: %s" % path)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
