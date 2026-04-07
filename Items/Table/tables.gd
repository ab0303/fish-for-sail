extends Node3D

@export var area: InteractableArea
@export var progress: ProgressBar
@export var result_scene: PackedScene  # drag your cooked fish .tscn here
@export var automatic : bool = false
@export var source : bool = false
var player_interactor: PlayerInteractor

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	player_interactor = player.get_node("PlayerInteractor") as PlayerInteractor
	
func _process(delta: float) -> void:
	station(delta)
	if progress.value >= 100:
			progress.value = 0
			_swap_to_result()

func station(delta):
	if area.inventory.size()!=0:
		progress.value += 20 * delta

func _swap_to_result() -> void:
	if result_scene == null:
		area.take_item()
		get_parent().get_parent().fed=true
