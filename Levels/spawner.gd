extends Node3D

signal customer_spawned(customer)

@export var customer_scene: PackedScene
@export var ocean_mesh: MeshInstance3D
@export var boat: Node3D
@export var customer_container: Node
@export var min_distance: float = 15.0
@export var max_distance: float = 30.0
@export var spawn_interval := 5.0

var timer := 0.0

func _process(delta: float) -> void:
	timer += delta
	if timer >= spawn_interval:
		timer = 0.0
		try_spawn()

func try_spawn() -> void:
	var docks = get_tree().get_nodes_in_group("dock_stations")
	var free_docks = docks.filter(func(d): return not d.is_occupied)
	if free_docks.is_empty():
		return
	var dock = free_docks.pick_random()
	dock.occupy(null)
	var c = customer_scene.instantiate()
	c.init(dock)
	customer_container.add_child(c)
	c.global_position = random_ocean_position()
	dock.occupy(c)
	emit_signal("customer_spawned",c)

func random_ocean_position() -> Vector3:
	var aabb = ocean_mesh.get_aabb()
	var global_center = ocean_mesh.global_position
	var half = aabb.size / 2.0
	var attempts := 0
	while attempts < 100:
		var x = randf_range(global_center.x - half.x, global_center.x + half.x)
		var z = randf_range(global_center.z - half.z, global_center.z + half.z)
		var pos = Vector3(x, boat.global_position.y, z)
		var dist = Vector2(pos.x, pos.z).distance_to(Vector2(boat.global_position.x, boat.global_position.z))
		if dist >= min_distance and dist <= max_distance:
			return pos
		attempts += 1
	var angle = randf() * TAU
	return boat.global_position + Vector3(cos(angle) * min_distance, 0.0, sin(angle) * min_distance)
