extends Node3D
class_name Filter

@export var item: String = ""
var result

func _ready() -> void:
	result = RecipeDB.get_result_scene(item)
	#print(result)
