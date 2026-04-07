extends Node3D
class_name PlayerInteractor

@export var hand_slot: Marker3D #Where the holding items are positioned in 3d space
var current_area: Area3D = null #Which area is being interacted with
var hand: Node3D = null  #Hand is what is being held

#Handles the interact input
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if (current_area is InteractableArea):
			_try_interact() 

#Tries to interact with an area
func _try_interact() -> void:
	if current_area == null:
		return

	var parent = current_area.get_parent()

	# If interacting with a plate sitting on a surface
	if parent is Plate:
		if hand == null:
			# Empty hand — pick up the whole plate
			_attach_to_hand(parent)
			hand = parent
		elif hand is Plate:
			# Holding a plate, do nothing (can't plate on plate)
			pass
		else:
			# Holding an item — put it into the plate
			var hand_item = hand as Item
			if hand_item and (parent as Plate).add_item(hand_item):
				hand = null
		return

	# Normal area interaction
	if hand == null:
		if current_area.inventory.size() > 0:
			hand = current_area.take_item()
			_attach_to_hand(hand)
	else:
		if hand is Plate:
			# Holding a plate — put it down if area is free
			if current_area.can_accept():
				current_area.place_item(hand as Item)
				hand = null
			elif current_area.held_item != null:
				# Surface has item — suck it into the plate
				var other = current_area.take_item() as Item
				if other and (hand as Plate).add_item(other):
					pass
		else:
			var hand_item = hand as Item
			if hand_item == null:
				return
			if current_area.can_accept():
				current_area.place_item(hand_item)
				hand = null
			elif current_area.held_item is Plate:
				# Surface has a plate — add item into it
				if (current_area.held_item as Plate).add_item(hand_item):
					hand = null
			elif current_area.held_item != null:
				var other = current_area.take_item()
				current_area.place_item(hand_item)
				hand = other
				_attach_to_hand(hand)

func try_place_on_plate(plate: Plate) -> void:
	#Safety check to see if our hand has anything (MAYBE REDUNDANT CAUS THERE IS A CHECK EARLIER)
	if hand == null:
		return
	#If the plate's slots are full  we do nothing and return
	if plate.is_full():
		print("Plate is full!")
		return
	
	hand_slot.remove_child(hand) #We remove our held item as a node in space
	plate.add_item(hand as Item) #We add our item to the plate
	hand = null #We remove our held item as data held in hand

func _attach_to_hand(item: Node3D) -> void:
	#if the thing we are picking up has a parent we remove the item from them
	if item.get_parent() != null:
		item.get_parent().remove_child(item)
	#We add the same item to our hand slot and position it properly in the 3DMarker
	hand_slot.add_child(item)
	item.position = Vector3.ZERO
	item.rotation = Vector3.ZERO
	if item is Plate:
		print(item.items)

#Signals saying which area is being iteracted with
func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.is_in_group("interactable_area"):
		current_area = area

func _on_area_3d_area_exited(area: Area3D) -> void:
	if area == current_area:
		current_area = null
