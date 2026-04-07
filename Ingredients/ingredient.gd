class_name Ingredient
extends Resource

@export var type: String = ""
@export var state: String = "raw"
var actions_done: Array[String] = []

func apply_action(action: String) -> void:
	actions_done.append(action)
	state = action + "ed"

func reset() -> void:
	state = "raw"
	actions_done.clear()
