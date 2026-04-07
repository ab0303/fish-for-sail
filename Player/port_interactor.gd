extends Node3D
class_name PortInteractor

var port_grid: PortGrid = null
var carried_station: Node3D = null
var carried_scene_key: String = ""

func _ready() -> void:
	port_grid = get_tree().get_first_node_in_group("port_grid")

func _get_cell_in_front(player: CharacterBody3D) -> Vector2i:
	var forward = player.global_transform.basis.z
	var pos_in_front = player.global_position + forward * BoatLayout.CELL_SIZE
	return BoatLayout.world_to_grid(pos_in_front)

func _input(event: InputEvent) -> void:
	if port_grid == null:
		return
	if not event.is_action_pressed("interact"):
		return
	
	var player = get_parent()
	var cell = _get_cell_in_front(player)
	
	if not port_grid.is_valid_cell(cell):
		return
	
	if carried_station == null:
		if not port_grid.is_empty_cell(cell):
			carried_scene_key = BoatLayout.stations[cell]
			carried_station = port_grid.pickup_station(cell)
			_attach_to_player(carried_station)
			player.set_state(player.State.PORT_CARRYING)
	else:
		if port_grid.is_empty_cell(cell):
			port_grid.place_station(cell, carried_station, carried_scene_key)
			_detach_from_player(carried_station, cell)
		else:
			var other_key = BoatLayout.stations[cell]
			var other_instance = port_grid.pickup_station(cell)
			port_grid.place_station(cell, carried_station, carried_scene_key)
			_detach_from_player(carried_station, cell)
			carried_scene_key = other_key
			carried_station = other_instance
			_attach_to_player(carried_station)
			return
		
		carried_station = null
		carried_scene_key = ""
		player.set_state(player.State.PORT_IDLE)

func _attach_to_player(station: Node3D) -> void:
	if station.get_parent() != null:
		station.get_parent().remove_child(station)
	add_child(station)
	station.position = Vector3(0, 0.5, BoatLayout.CELL_SIZE)

func _detach_from_player(station: Node3D, cell: Vector2i) -> void:
	if station.get_parent() != null:
		station.get_parent().remove_child(station)
	port_grid.add_child(station)
	station.global_position = BoatLayout.grid_to_world(cell)
