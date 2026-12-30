extends Node

signal changed

var items: Array[InventoryItem] = []
var active_item: InventoryItem = null

func add(item: InventoryItem) -> void:
	if item == null:
		return
	if not items.has(item):
		items.append(item)
		changed.emit()

func remove(item: InventoryItem) -> void:
	if item == null:
		return
	if items.has(item):
		items.erase(item)
		if active_item == item:
			active_item = null
		changed.emit()

func has_id(item_id: StringName) -> bool:
	for item in items:
		if item != null and item.id == item_id:
			return true
	return false

func arm(item: InventoryItem) -> void:
	if item == null:
		active_item = null
		changed.emit()
		return
	if active_item == item:
		active_item = null
	else:
		active_item = item
	changed.emit()

func clear_active() -> void:
	if active_item != null:
		active_item = null
		changed.emit()
