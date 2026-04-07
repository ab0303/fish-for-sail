extends Area3D
class_name InteractableArea

@export var slot_markers: Array[Marker3D]
@export var inventory: Array[Item]
@export var inv_max_size: int = 1
var filter: Filter = null
var held_item: Item = null


signal item_placed(item: Item)
signal item_taken(item: Item)

func _ready() -> void:
	sort_inventory()

func can_accept() -> bool:
	return inventory.size()<inv_max_size

func sort_inventory():
	inventory.clear()
	for child in get_children():
		if child is Item:
			inventory.append(child)
			var marker = slot_markers[inventory.find(child)]
			child.global_position=marker.global_position
			child.global_rotation=marker.global_rotation
	if inventory.size()>0:
		held_item = inventory[0]
		
func place_item(item: Item) -> void:
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	add_child(item)
	sort_inventory()
	item_placed.emit(item)

func take_item() -> Item:
	if inventory.size()==0:
		return null
	var item = inventory.pop_front()
	remove_child(item)
	sort_inventory()
	item_taken.emit(item)
	return item
