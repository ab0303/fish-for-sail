extends Node3D

@onready var player = $Player

func _ready() -> void:
	player.set_state(player.State.PORT_IDLE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("leave"):
		BoatLayout.save_layout()
		get_tree().change_scene_to_file.call_deferred("res://Levels/TestWorld.tscn")
