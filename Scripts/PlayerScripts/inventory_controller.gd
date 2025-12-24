extends Node

@export var inventory: Inventory

func _ready() -> void:
	if not inventory:
		inventory = Inventory.new()
	
	EventManager.trash_collected.connect(_on_trash_collected)

func _on_trash_collected(data: TrashData) -> void:
	inventory.add_item(data)
