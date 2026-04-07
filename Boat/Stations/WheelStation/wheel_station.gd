extends Node3D

var Boat: CharacterBody3D
var player_interactor: PlayerInteractor
var in_control := false
var player: CharacterBody3D

func _ready() -> void:
	Boat = get_tree().get_first_node_in_group("main_boat")
	player = get_tree().get_first_node_in_group("player")
	player_interactor = player.get_node("PlayerInteractor") as PlayerInteractor

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact"):
		if player_interactor.current_area == $Area3D:
			if Boat == null:
				return
			in_control = !in_control
			Boat.at_helm = in_control
			lock_player_movement(in_control)

func lock_player_movement(control: bool) -> void:
	if control:
		player.set_state(player.State.SAILING_AT_HELM)
	else:
		player.set_state(player.State.SAILING)
