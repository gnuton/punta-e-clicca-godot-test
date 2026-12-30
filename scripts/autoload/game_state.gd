extends Node

# Minimal global state placeholder for the point-and-click starter.
var current_room: String = ""

func go_to_room(room_path: String) -> void:
	current_room = room_path
	get_tree().change_scene_to_file(room_path)
