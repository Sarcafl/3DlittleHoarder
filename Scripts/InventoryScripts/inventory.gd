class_name Inventory
extends Resource

# Internal structure: Array of { "id": String, "base_data": TrashData, "stack": Array[TrashData] }
var _slots: Array = [] 
var selected_index: int = 0

func add_item(item: TrashData) -> void:
	# Try to find existing stack
	for i in range(_slots.size()):
		if _slots[i]["id"] == item.id:
			_slots[i]["stack"].append(item)
			
			# If we just added to the currently selected stack, update UI
			if i == selected_index:
				EventManager.inventory_updated.emit()
			return

	# No stack found, create new slot
	var new_slot = {
		"id": item.id,
		"base_data": item,
		"stack": [item]
	}
	_slots.append(new_slot)
	
	# If this is the first item ever, reset index
	if _slots.size() == 1:
		selected_index = 0
		
	EventManager.inventory_updated.emit()

func cycle_selection(direction: int) -> void:
	if _slots.is_empty():
		return
		
	selected_index += direction
	
	if selected_index >= _slots.size():
		selected_index = 0
	elif selected_index < 0:
		selected_index = _slots.size() - 1
		
	EventManager.inventory_updated.emit()

# Returns the actual data to be shot, removing it from the stack
func remove_selected_item() -> TrashData:
	if _slots.is_empty():
		return null
		
	var current_slot = _slots[selected_index]
	var stack = current_slot["stack"]
	
	if stack.is_empty():
		return null
		
	var item_to_shoot = stack.pop_back()
	
	# If stack is now empty, remove the slot entirely
	if stack.is_empty():
		_slots.remove_at(selected_index)
		# Correct index if we removed the last item in the list
		if selected_index >= _slots.size():
			selected_index = max(0, _slots.size() - 1)
			
	EventManager.inventory_updated.emit()
	return item_to_shoot

# Used by UI to get the icon/data for a specific slot position
func get_slot_data_relative(offset: int) -> TrashData:
	if _slots.is_empty():
		return null
		
	var index = (selected_index + offset) % _slots.size()
	if index < 0:
		index += _slots.size()
		
	return _slots[index]["base_data"]

# Used by UI to get the count of the CURRENT selection
func get_selected_count() -> int:
	if _slots.is_empty():
		return 0
	return _slots[selected_index]["stack"].size()

func get_slot_count() -> int:
	return _slots.size()

func is_empty() -> bool:
	return _slots.is_empty()
