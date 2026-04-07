extends Camera3D

@export var target: Node3D  # drag the boat here
@export var offset: Vector3 = Vector3(0, 10, 10)

func _physics_process(delta: float) -> void:
	global_position = target.global_position + offset
	look_at(target.global_position)
