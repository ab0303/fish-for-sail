extends Node

# Drag your item scenes into these exports in the inspector
@export var fish_scene: PackedScene
@export var cooked_fish_scene: PackedScene
@export var plate_scene: PackedScene
@export var lemon_scene: PackedScene
@export var egglemon_scene: PackedScene
@export var dirty_plate_scene: PackedScene
# add more as you expand

func _ready() -> void:
	RecipeDB.register_scene("egglemon_fish", egglemon_scene)
	RecipeDB.register_scene("fish", fish_scene)
	RecipeDB.register_scene("cooked_fish", cooked_fish_scene)
	RecipeDB.register_scene("plate",plate_scene)
	RecipeDB.register_scene("lemon",lemon_scene)
	RecipeDB.register_scene("dirty_plate",dirty_plate_scene)
