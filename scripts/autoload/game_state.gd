extends Node

signal line_shown(text: String)

# Minimal global state placeholder for the point-and-click starter.
var current_room: String = ""
var flags: Dictionary = {}

func show_line(text: String) -> void:
	line_shown.emit(text)

func go_to_room(room_path: String) -> void:
	current_room = room_path
	get_tree().change_scene_to_file(room_path)
