extends Node3D

@export var progress: ProgressBar
@export var area: Area3D
@export var speed: int =20
@export var instant: bool = false
@export var source_item: String
var player_interactor : PlayerInteractor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	player_interactor = player.get_node("PlayerInteractor") as PlayerInteractor

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_tree().current_scene.name == "Port":
		return
	if Input.is_action_pressed("interact") and player_interactor.current_area == area:
		if !instant:
			progress.value += speed * delta
			if progress.value >= progress.max_value:
				try_giving()
		else:
			try_giving()
func try_giving():
	if player_interactor.hand==null:
		var result_scene = RecipeDB.get_result_scene(source_item)
		var result = result_scene.instantiate() as Item
		player_interactor.hand = result
		player_interactor._attach_to_hand(result)
		progress.value=0
