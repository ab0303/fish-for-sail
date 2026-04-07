extends Node3D
signal port_reached
var boat

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("main_boat"):
		boat = body
		boat.FORWARD_SPEED = 0
		emit_signal("port_reached")
		get_tree().change_scene_to_file("res://Port/port.tscn")
