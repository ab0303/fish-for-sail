extends Node

const RECIPES = preload("res://data/recipes.json")
var all: Array = []

# Register result scenes here
# key: result type string, value: PackedScene
var result_scenes: Dictionary = {}

func _ready() -> void:
	all = RECIPES.data
	all.sort_custom(func(a, b):
		return (a.ingredients.size() + a.actions.size()) > (b.ingredients.size() + b.actions.size())
	)

func register_scene(type: String, scene: PackedScene) -> void:
	result_scenes[type] = scene

func get_result_scene(type: String) -> PackedScene:
	return result_scenes.get(type, null)
	
# RecipeDB.gd
func get_result_texture(type: String) -> Texture2D:
	var scene = result_scenes.get(type, null)
	if not scene:
		push_error("No scene registered for: " + type)
		return null
	var instance = scene.instantiate() as Item
	print("instance: ", instance)
	print("instance.img: ", instance.img)
	print("instance.type: ", instance.type)
	var texture = instance.img
	instance.free()
	return texture

func check_recipe(items: Array) -> String:
	for recipe in all:
		if _matches(items, recipe):
			return recipe.result
	return ""

func _matches(items: Array, recipe: Dictionary) -> bool:
	var held_types = items.map(func(i): return i.type)
	for required in recipe.ingredients:
		if not held_types.has(required):
			return false

	var all_actions: Array[String] = []
	for item in items:
		all_actions.append_array(item.actions_done)
	for required in recipe.actions:
		if not all_actions.has(required):
			return false

	return true
