extends Node

func _ready() -> void:
	var platforms_node = get_tree().get_first_node_in_group("platforms")
	if platforms_node == null:
		print("ERROR: No node in group 'platforms' found")
		return
	
	print("# Paste this into BoatLayout._init_default_layout()")
	for child in platforms_node.get_children():
		var cell = BoatLayout.world_to_grid(child.global_position)
		print("platforms[Vector2i(%d, %d)] = true" % [cell.x, cell.y])
