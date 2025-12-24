extends Control

@export var inventory_reference: Inventory

@export_group("UI Nodes")
@export var prev_texture: TextureRect
@export var selected_texture: TextureRect
@export var next_texture: TextureRect
@export var count_label: Label
@export var panel : Panel

const RARITY_COLORS = {
	0: Color.WHITE,           # Common
	1: Color.GREEN_YELLOW,    # Uncommon
	2: Color.SKY_BLUE,        # Rare
	3: Color.PURPLE,          # Epic
	4: Color.ORANGE           # Legendary
}

func _ready() -> void:
	EventManager.inventory_updated.connect(_update_ui)
	_update_ui()

func _input(event: InputEvent) -> void:
	if not inventory_reference or inventory_reference.is_empty():
		return

	if event.is_action_pressed("inventory_cycle_left"):
		inventory_reference.cycle_selection(-1)
	elif event.is_action_pressed("inventory_cycle_right"):
		inventory_reference.cycle_selection(1)

func _update_ui() -> void:
	if not inventory_reference:
		return
		
	# Update the count label for the item selected
	var item_count = inventory_reference.get_selected_count()
	count_label.text = str(item_count)
	
	var total_slots = inventory_reference.get_slot_count()
	
	if total_slots == 0:
		_clear_textures()
		return

	# Update Center (Selected)
	var current_item = inventory_reference.get_slot_data_relative(0)
	_set_texture(selected_texture, current_item)
	_update_rarity_border(current_item)
	# Update Left (Previous)
	if total_slots >= 2:
		var prev_item = inventory_reference.get_slot_data_relative(-1)
		_set_texture(prev_texture, prev_item)
	else:
		prev_texture.texture = null

	# Update Right (Next)
	if total_slots >= 3:
		var next_item = inventory_reference.get_slot_data_relative(1)
		_set_texture(next_texture, next_item)
	else:
		next_texture.texture = null

func _set_texture(rect: TextureRect, item: TrashData) -> void:
	if item and item.icon:
		rect.texture = item.icon
	else:
		rect.texture = null

func _clear_textures() -> void:
	prev_texture.texture = null
	selected_texture.texture = null
	next_texture.texture = null
func _update_rarity_border(item: TrashData):
	if not panel: 
		return
		
	if item:
		panel.visible = true
		var rarity_int = int(item.rarity)
		if RARITY_COLORS.has(rarity_int):
			panel.self_modulate = RARITY_COLORS[rarity_int]
		else:
			panel.self_modulate = Color.WHITE
	else:
		panel.visible = false
