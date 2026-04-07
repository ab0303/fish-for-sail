extends Node3D


func _ready() -> void:
	# Test 1: flour + water = dough
	var flour = Item.new()
	flour.type = "flour"
	var water = Item.new()
	water.type = "water"
	print(RecipeDB.check_recipe([flour, water])) # should print "dough"

	# Test 2: flour + knead action = dough
	var flour2 = Item.new()
	flour2.type = "flour"
	flour2.apply_action("knead")
	print(RecipeDB.check_recipe([flour2])) # should print "dough"

	# Test 3: no match
	var egg = Item.new()
	egg.type = "egg"
	print(RecipeDB.check_recipe([egg])) # should print ""
