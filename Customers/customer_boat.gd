extends Node3D

signal patience_run_out

const SPEED = 8.0
const DOCK_DISTANCE = 6
var assigned_dock: Node3D = null
var order_item: String = ""
var docked := false
var leaving := false
var patience_expired:= false

@export var item_tex: TextureRect
@export var patience_speed: int
@export var patience_bar: ProgressBar
@export var ui_size: Vector2 = Vector2(64, 64)
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

func init(dock: Node3D) -> void:
	assigned_dock = dock

func _ready() -> void:
	item_tex.visible = false
	patience_bar.visible = false
	item_tex.custom_minimum_size = ui_size
	item_tex.size = ui_size
	item_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	patience_bar.custom_minimum_size = ui_size
	patience_bar.size = ui_size
	patience_bar.max_value = 100.0
	patience_bar.value = 0.0
	# Force size after theme has been applied
	patience_bar.set_deferred("size", ui_size)

	nav_agent.velocity_computed.connect(_on_velocity_computed)
	await get_tree().physics_frame
	nav_agent.target_position = assigned_dock.global_position

func order():
	var order = RecipeDB.all.pick_random()
	while order["result"] in ["plate", "dirty_plate"]:
		order = RecipeDB.all.pick_random()
	order_item = order["result"]
	item_tex.texture = RecipeDB.get_result_texture(order_item)
	patience_bar.value = 0.0
	item_tex.visible = true
	patience_bar.visible = true

func _update_ui_position() -> void:
	var camera = get_tree().root.get_viewport().get_camera_3d()
	if not camera:
		return
	var screen_pos = camera.unproject_position(global_position + Vector3(0, 1.5, 0))
	# Both sit at the same position, perfectly overlapping
	item_tex.global_position = screen_pos - ui_size / 2.0
	patience_bar.global_position = screen_pos - ui_size / 2.0

func _process(delta: float) -> void:
	if docked:
		patience_bar.value += patience_speed * delta
		_update_ui_position()
		if not patience_expired and patience_bar.value >= patience_bar.max_value:
			patience_expired = true
			patience_run_out.emit()
		return
	
	var target = get_tree().get_first_node_in_group("customer_spawn").global_position if leaving else assigned_dock.global_position
	nav_agent.target_position = target
	var dist = global_position.distance_to(target)
	if dist < DOCK_DISTANCE:
		if leaving:
			queue_free()
		else:
			dock()
		return
	if nav_agent.is_navigation_finished():
		return
	var next_pos = nav_agent.get_next_path_position()
	var dir = next_pos - global_position
	dir.y = 0
	if dir.length() < 0.01:
		return
	global_position += dir.normalized() * SPEED * delta
	var look_target = global_position + dir.normalized()
	look_target.y = global_position.y
	look_at(look_target, Vector3.UP)
	nav_agent.set_velocity(dir.normalized() * SPEED)

func _on_velocity_computed(safe_velocity: Vector3) -> void:
	if docked or leaving:
		return
	if safe_velocity.length() > 0.1:
		global_position += safe_velocity.normalized() * SPEED * get_process_delta_time()

func dock() -> void:
	order()
	docked = true
	reparent(assigned_dock, true)
	global_rotation.y = assigned_dock.get_parent().global_rotation.y
	var target_global = assigned_dock.global_position + assigned_dock.global_transform.basis.z * -2.5
	var target_local = assigned_dock.to_local(target_global)
	var tween = create_tween()
	tween.tween_property(self, "position", target_local, 0.3).set_trans(Tween.TRANS_SINE)

func leave() -> void:
	var dirty_plate_scene = RecipeDB.get_result_scene("dirty_plate")
	print("dirty_plate_scene: ", dirty_plate_scene)
	if dirty_plate_scene:
		var dirty_plate = dirty_plate_scene.instantiate() as Item
		print("dirty_plate instance: ", dirty_plate)
		assigned_dock.dirty_station.InteractableArea.place_item(dirty_plate)
	else:
		print("dirty_plate_scene is null - not registered or scene missing")
	
	docked = false
	leaving = true
	# ... rest of your leave() code
	docked = false
	leaving = true
	item_tex.visible = false
	patience_bar.visible = false
	if assigned_dock:
		assigned_dock.vacate()
		assigned_dock = null
	var container = get_tree().get_first_node_in_group("customer_container")
	var world_pos = global_position
	reparent(container)
	global_position = world_pos

func _on_interactable_area_item_placed(item: Item) -> void:
	var held = $InteractableArea.held_item
	if held is Plate and held.items[0].type == order_item:
		Currency.add(10)
		leave()
