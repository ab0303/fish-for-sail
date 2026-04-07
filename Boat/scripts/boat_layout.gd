extends Node

# Which platform cells exist
var platforms: Dictionary = {} # Vector2i -> true
# What station is on each cell (if any)
var stations: Dictionary = {} # Vector2i -> String (scene path)
const STATION_SCENES = {
	"cooking": "res://Boat/Stations/CookingStation/cooking_station.tscn",
	"dock": "res://Boat/Stations/DockStation/dock_station.tscn",
	"fishing": "res://Boat/Stations/FishingStation/fishing_station.tscn",
	"lemon": "res://Boat/Stations/Lemon Station/lemon_station.tscn",
	"plate": "res://Boat/Stations/Plate Station/plate_station.tscn",
	"sink": "res://Boat/Stations/SinkStation/sink_station.tscn",
	"wheel": "res://Boat/Stations/WheelStation/wheel_station.tscn",
	"table": "res://Boat/Stations/TableStation/table_station.tscn"
}

const SAVE_PATH = "user://boat_layout.json"
const CELL_SIZE = 2.0 # Match your platform size

func _ready() -> void:
	if not load_layout():
		_init_default_layout()

# Convert a world position to grid coordinates
func world_to_grid(world_pos: Vector3) -> Vector2i:
	return Vector2i(
		roundi(world_pos.x / CELL_SIZE),
		roundi(world_pos.z / CELL_SIZE)
	)

# Convert grid coordinates back to world position
func grid_to_world(cell: Vector2i) -> Vector3:
	return Vector3(cell.x * CELL_SIZE, 0.0, cell.y * CELL_SIZE)

func place_station(cell: Vector2i, scene_path: String) -> void:
	stations[cell] = scene_path

func remove_station(cell: Vector2i) -> void:
	stations.erase(cell)

func swap_stations(cell_a: Vector2i, cell_b: Vector2i) -> void:
	var path_a = stations.get(cell_a, "")
	var path_b = stations.get(cell_b, "")
	if path_a != "":
		stations[cell_b] = path_a
	else:
		stations.erase(cell_b)
	if path_b != "":
		stations[cell_a] = path_b
	else:
		stations.erase(cell_a)
		
func add_platform(cell: Vector2i) -> void:
	platforms[cell] = true

func has_platform(cell: Vector2i) -> bool:
	return platforms.has(cell)

func is_cell_empty(cell: Vector2i) -> bool:
	return not stations.has(cell)

func save_layout() -> void:
	var data = {
		"platforms": [],
		"stations": {}
	}
	for cell in platforms.keys():
		data["platforms"].append([cell.x, cell.y])
	for cell in stations.keys():
		data["stations"]["%d,%d" % [cell.x, cell.y]] = stations[cell]
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func load_layout() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed == null:
		return false
	platforms.clear()
	stations.clear()
	for cell_arr in parsed["platforms"]:
		platforms[Vector2i(cell_arr[0], cell_arr[1])] = true
	for key in parsed["stations"].keys():
		var parts = key.split(",")
		var cell = Vector2i(int(parts[0]), int(parts[1]))
		stations[cell] = parsed["stations"][key]
	return true

func _init_default_layout() -> void:
	for x in range(-3, 4):
		for z in range(-3, 4):
			platforms[Vector2i(x, z)] = true
	
	stations[Vector2i(0, 0)] = "cooking"
	stations[Vector2i(1, 0)] = "sink"
	stations[Vector2i(0, 1)] = "table"
	stations[Vector2i(2,0)] = "fishing"
	stations[Vector2i(-2,0)] = "lemon"
	stations[Vector2i(2,2)] = "plate"
	stations[Vector2i(2,1)] = "dock"
	stations[Vector2i(1,2)] = "wheel"
