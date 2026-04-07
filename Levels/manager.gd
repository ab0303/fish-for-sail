extends Node

@export var port: Node3D
@export var spawner: Node3D
@export var game_over_label: Label

func _ready() -> void:
	spawner.customer_spawned.connect(_on_customer_spawned)
	port.port_reached.connect(_on_port_reached)
	
func _on_port_reached():
	game_over_label.visible=true
	game_over_label.text="You reached the port! \n Press 'interact' to restart"
	
func _on_customer_spawned(customer):
	print("A")
	customer.patience_run_out.connect(_on_game_over)

func _on_game_over():
	game_over_label.visible=true
	game_over_label.text="You Lost \n Press 'interact' to restart"
	get_tree().paused=true
	# show your game over screen here
