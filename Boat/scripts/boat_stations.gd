extends Node3D
class_name BoatStations

const PLATFORM_SCENE = preload("res://Boat/Floor/floor.tscn")
var station_instances: Dictionary = {}

func _ready() -> void:
	_spawn_platforms()
	_spawn_stations()
	_update_boat_nodes()

func _update_boat_nodes() -> void:
	# Calculate grid bounds
	var min_x = INF; var max_x = -INF
	var min_z = INF; var max_z = -INF
	for cell in BoatLayout.platforms.keys():
		var world = BoatLayout.grid_to_world(cell)
		min_x = min(min_x, world.x)
		max_x = max(max_x, world.x)
		min_z = min(min_z, world.z)
		max_z = max(max_z, world.z)
	
	var center_x = (min_x + max_x) / 2.0
	var center_z = (min_z + max_z) / 2.0
	var size_x = (max_x - min_x) + BoatLayout.CELL_SIZE
	var size_z = (max_z - min_z) + BoatLayout.CELL_SIZE
	
	# Resize CollisionShape3D
	var collision = get_parent().get_node_or_null("CollisionShape3D")
	if collision and collision.shape is BoxShape3D:
		collision.shape.size = Vector3(size_x, collision.shape.size.y, size_z)
		collision.position = Vector3(center_x, collision.position.y, center_z)
	
	# Resize NavigationObstacle3D — update its vertices to match bounds
	var nav = get_parent().get_node_or_null("NavigationObstacle3D")
	if nav:
		nav.vertices = PackedVector3Array([
			Vector3(min_x - BoatLayout.CELL_SIZE / 2, 0, min_z - BoatLayout.CELL_SIZE / 2),
			Vector3(max_x + BoatLayout.CELL_SIZE / 2, 0, min_z - BoatLayout.CELL_SIZE / 2),
			Vector3(max_x + BoatLayout.CELL_SIZE / 2, 0, max_z + BoatLayout.CELL_SIZE / 2),
			Vector3(min_x - BoatLayout.CELL_SIZE / 2, 0, max_z + BoatLayout.CELL_SIZE / 2),
		])
	
	# Reposition Camera
	var camera = get_parent().get_node_or_null("Camera3D")
	if camera:
		camera.position = Vector3(center_x, camera.position.y, center_z+10)

func _spawn_platforms() -> void:
	for cell in BoatLayout.platforms.keys():
		var instance = PLATFORM_SCENE.instantiate()
		add_child(instance)
		instance.position = BoatLayout.grid_to_world(cell)
		instance.name = "Platform_%d_%d" % [cell.x, cell.y]

func _spawn_stations() -> void:
	for cell in BoatLayout.stations.keys():
		var key = BoatLayout.stations[cell]
		if not BoatLayout.STATION_SCENES.has(key):
			push_error("BoatStations: unknown station key: " + key)
			continue
		var scene = load(BoatLayout.STATION_SCENES[key]) as PackedScene
		if scene == null:
			push_error("BoatStations: could not load scene: " + BoatLayout.STATION_SCENES[key])
			continue
		var instance = scene.instantiate()
		add_child(instance)
		instance.position = BoatLayout.grid_to_world(cell) + Vector3(0,0.4,0)
		station_instances[cell] = instance
