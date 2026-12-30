extends CanvasLayer

@onready var hover_label: Label = $HoverLabel
@onready var inventory_bar: HBoxContainer = $InventoryPanel/MarginContainer/HBox/InventoryBar

func _ready() -> void:
	Inventory.changed.connect(_refresh_inventory)
	GameState.line_shown.connect(_on_line_shown)
	_refresh_inventory()
	hover_label.text = "Left click to interact. Right click to examine. Esc to menu."

func _on_line_shown(text: String) -> void:
	hover_label.text = text

func set_hover(text: String) -> void:
	hover_label.text = text

func _refresh_inventory() -> void:
	for child in inventory_bar.get_children():
		child.queue_free()
	for item in Inventory.items:
		if item == null:
			continue
		var button := Button.new()
		button.text = item.display_name
		button.tooltip_text = item.description
		button.custom_minimum_size = Vector2(72, 28)
		button.toggle_mode = false
		if Inventory.active_item == item:
			button.text = "[%s]" % item.display_name
			button.modulate = Color(1.0, 1.0, 0.6)
		var captured := item
		button.pressed.connect(func() -> void:
			Inventory.arm(captured)
		)
		inventory_bar.add_child(button)
