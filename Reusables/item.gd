class_name Item
extends Node3D

@export var type: String = ""        # "flour", "patty", "dough"
@export var img: Texture2D
var state: String = "raw"            # "raw", "chopped", "cooked", "burnt"
var actions_done: Array[String] = []

func apply_action(action: String) -> void:
	actions_done.append(action)
	state = action + "ed"

func reset() -> void:
	state = "raw"
	actions_done.clear()
