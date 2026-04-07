extends Node3D

var player_interactor : PlayerInteractor

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	player_interactor = player.get_node("PlayerInteractor") as PlayerInteractor


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
