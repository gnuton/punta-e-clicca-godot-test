class_name Hotspot
extends Area2D

signal hotspot_clicked(hotspot: Hotspot, button_index: int)

@export var id: StringName
@export var display_name: String = ""
@export var default_action: StringName = &"look"
@export_multiline var examine_text: String = ""
@export var pickup_item: InventoryItem
@export var required_item_id: StringName = &""
@export_multiline var use_success_text: String = ""
@export_multiline var use_fail_text: String = "That doesn't work."
@export var gives_item_on_use: InventoryItem
@export var consume_required_item: bool = false
@export var disappear_on_pickup: bool = true
@export var disappear_on_success_use: bool = false

@onready var interaction_point: Marker2D = $InteractionPoint

func _ready() -> void:
	input_event.connect(_on_input_event)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			hotspot_clicked.emit(self, mb.button_index)

func run_action(_actor: Node, active_item: InventoryItem) -> void:
	if active_item != null:
		if required_item_id != &"" and active_item.id == required_item_id:
			var line := use_success_text if use_success_text != "" else examine_text
			if line != "":
				GameState.show_line(line)
			if consume_required_item:
				Inventory.remove(active_item)
			Inventory.clear_active()
			if gives_item_on_use != null:
				Inventory.add(gives_item_on_use)
			if disappear_on_success_use:
				queue_free()
		else:
			GameState.show_line(use_fail_text)
			Inventory.clear_active()
		return

	match String(default_action):
		"look":
			GameState.show_line(examine_text)
		"pickup":
			if pickup_item != null:
				Inventory.add(pickup_item)
				GameState.show_line("Picked up %s." % pickup_item.display_name)
				if disappear_on_pickup:
					queue_free()
				else:
					default_action = &"look"
			else:
				GameState.show_line(examine_text)
		"use":
			if examine_text != "":
				GameState.show_line(examine_text)
			else:
				GameState.show_line("Nothing happens.")
		_:
			GameState.show_line(examine_text)
