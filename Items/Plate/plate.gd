class_name Plate
extends Item

@export var max_items: int = 4
@export var item_slots: Array[Marker3D] = []
var items: Array[Item] = []

# No InteractableArea, no _ready signals
# The plate is just an Item that can hold other items

func add_item(item: Item) -> bool:
	if items.size() >= max_items:
		return false
	items.append(item)
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	add_child(item)
	_reposition_items()
	_check_recipe()
	return true

func _reposition_items() -> void:
	for i in items.size():
		if i < item_slots.size():
			items[i].position = item_slots[i].position
			items[i].rotation = item_slots[i].rotation

func take_item() -> Item:
	if items.is_empty():
		return null
	var item = items.pop_back()
	remove_child(item)
	return item

func is_full() -> bool:
	return items.size() >= max_items

func _check_recipe() -> void:
	# Apply combine to all items temporarily
	for item in items:
		if not item.actions_done.has("combine"):
			item.actions_done.append("combine")

	var result_type = RecipeDB.check_recipe(items)
	print("result type is: ", result_type)
	if result_type != "":
		_combine(result_type)
	else:
		for item in items:
			item.actions_done.erase("combine")

func _combine(result_type: String) -> void:
	for item in items:
		item.queue_free()
	items.clear()

	var result_scene = RecipeDB.get_result_scene(result_type)
	if result_scene:
		var result_item = result_scene.instantiate() as Item
		items.append(result_item)
		add_child(result_item)
		_reposition_items()
