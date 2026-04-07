extends Node3D
@export var progress: ProgressBar
@export var area: Area3D
@export var speed: int = 20
@export var automatic: bool = false
@export var action: String
var player_interactor: PlayerInteractor

func _ready() -> void:
	# Get a reference to the player and their interactor component
	# so we can check if the player is at THIS station
	var player = get_tree().get_first_node_in_group("player")
	player_interactor = player.get_node("PlayerInteractor") as PlayerInteractor

func _process(delta: float) -> void:
	# If progress bar is full, reset it and trigger the result
	if progress.value >= progress.max_value:
		progress.value = 0
		_on_action_complete()
	else:
		station(delta)

func _can_process() -> bool:
	# Get the item currently in the station
	var item = area.held_item as Item
	
	# If there's no item, obviously can't process
	if item == null:
		return false
	
	# Ask RecipeDB: does any recipe exist that uses this item
	# with this station's action? For example:
	# item.type = "fish", action = "cook" → looks for a recipe
	# with ingredient "fish" and action "cook"
	# If no recipe matches, there's no point filling the progress bar
	var item_copy = Item.new()
	item_copy.type = item.type
	item_copy.actions_done = item.actions_done.duplicate()
	item_copy.apply_action(action)
	var result = RecipeDB.check_recipe([item_copy])
	item_copy.free()
	
	# Returns true if a matching recipe was found, false if not
	return result != ""

func station(delta: float) -> void:
	# No items in station, nothing to do
	if area.inventory.size() == 0:
		return
	
	# Check if the item can actually be processed before filling bar
	# This prevents wasting time cooking something with no recipe
	if not _can_process():
		return
	
	if automatic:
		# Station works on its own without player input (e.g. an oven)
		progress.value += speed * delta
	else:
		# Station only works while player holds the action button
		# AND is standing at THIS station's area
		if Input.is_action_pressed("action") and player_interactor.current_area == area:
			progress.value += speed * delta

func _on_action_complete() -> void:
	# Get the item in the station
	var item = area.held_item as Item
	# Apply the station's action to the item's history
	# e.g. adds "cook" to actions_done so the recipe checker can match it
	if item and action != "":
		item.apply_action(action)
	_swap_to_result()

func _swap_to_result() -> void:
	var item = area.held_item as Item
	if item == null:
		return
	# Ask RecipeDB what recipe matches this item + its actions
	var result_type = RecipeDB.check_recipe([item])
	# Get the scene to spawn for that result type
	# If no match, result_scene will be null and we bail out
	var result_scene = RecipeDB.get_result_scene(result_type) if result_type != "" else null
	if result_scene == null:
		return
	# Spawn the result item, remove the old item, place the new one
	var result = result_scene.instantiate() as Item
	area.take_item()
	area.place_item(result)
