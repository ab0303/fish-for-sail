extends Label


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused and event.is_action_pressed("interact"):
		visible=false
		get_tree().paused = false
		get_tree().reload_current_scene()
