extends Node3D
class_name PortGrid

var station_instances: Dictionary = {} # Vector2i -> station Node3D

func _ready() -> void:
	_spawn_platforms()
	_spawn_stations()

const PLATFORM_SCENE = preload("res://Boat/Floor/floor.tscn")

func _spawn_platforms() -> void:
	for cell in BoatLayout.platforms.keys():
		var instance = PLATFORM_SCENE.instantiate()
		add_child(instance)
		instance.global_position = BoatLayout.grid_to_world(cell)
		instance.name = "Platform_%d_%d" % [cell.x, cell.y]

# PortGrid.gd
func _spawn_stations() -> void:
	for cell in BoatLayout.stations.keys():
		var key = BoatLayout.stations[cell]
		if not BoatLayout.STATION_SCENES.has(key):
			push_error("PortGrid: unknown station key: " + key)
			continue
		var scene = load(BoatLayout.STATION_SCENES[key]) as PackedScene
		if scene == null:
			push_error("PortGrid: could not load scene: " + BoatLayout.STATION_SCENES[key])
			continue
		var instance = scene.instantiate()
		add_child(instance)
		instance.global_position = BoatLayout.grid_to_world(cell)
		station_instances[cell] = instance

func get_cell_at_world_pos(world_pos: Vector3) -> Vector2i:
	return BoatLayout.world_to_grid(world_pos)

func is_valid_cell(cell: Vector2i) -> bool:
	return BoatLayout.has_platform(cell)

func is_empty_cell(cell: Vector2i) -> bool:
	return not station_instances.has(cell)

func pickup_station(cell: Vector2i) -> Node3D:
	if not station_instances.has(cell):
		return null
	var instance = station_instances[cell]
	station_instances.erase(cell)
	BoatLayout.remove_station(cell)
	return instance

func place_station(cell: Vector2i, instance: Node3D, scene_path: String) -> void:
	instance.global_position = BoatLayout.grid_to_world(cell)
	station_instances[cell] = instance
	BoatLayout.place_station(cell, scene_path)

func swap_stations(cell_a: Vector2i, cell_b: Vector2i) -> void:
	var instance_a = station_instances.get(cell_a)
	var instance_b = station_instances.get(cell_b)
	if instance_a:
		instance_a.global_position = BoatLayout.grid_to_world(cell_b)
		station_instances[cell_b] = instance_a
	if instance_b:
		instance_b.global_position = BoatLayout.grid_to_world(cell_a)
		station_instances[cell_a] = instance_b
	BoatLayout.swap_stations(cell_a, cell_b)
