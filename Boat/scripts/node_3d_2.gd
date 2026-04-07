@tool
extends Node3D

@export var platform_scene: PackedScene
@export var platform_size: float = 2.0
@export var grid_size: int = 7
@export var spawn: bool = false : set = _on_spawn

func _on_spawn(value: bool) -> void:
	if not value or not Engine.is_editor_hint():
		return
	if platform_scene == null:
		push_error("assign platform_scene in inspector")
		return
	
	for child in get_children():
		child.free()
	
	var root = get_tree().edited_scene_root
	var half = grid_size / 2
	for x in range(-half, half + 1):
		for z in range(-half, half + 1):
			var instance = platform_scene.instantiate()
			add_child(instance)
			instance.set_owner(root)
			for child in instance.get_children():
				child.set_owner(root)
			instance.position = Vector3(x * platform_size, 0.0, z * platform_size)
			instance.name = "Platform_%d_%d" % [x, z]
			print("Spawned: ", instance.name, " at ", instance.position)
	
	print("Done spawning")
