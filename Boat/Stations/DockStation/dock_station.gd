extends Node3D

@export var dirty_station: Node3D
var is_occupied := false
var customer: Node3D = null

func occupy(c: Node3D) -> void:
	is_occupied = true
	customer = c

func vacate() -> void:
	is_occupied = false
	customer = null
