extends  TextureProgressBar

var waiting:= false
# In your patience bar or customer script
@export var patience_speed:= 10.0
@export var target: Node3D  # the 3D node to float above

func _process(delta: float) -> void:
	if waiting:
		value += patience_speed * delta
		print(value)

	# Get the main 3D camera, not the CanvasLayer viewport
	var camera = get_tree().root.get_viewport().get_camera_3d()
	if camera and target:
		var screen_pos = camera.unproject_position(target.global_position + Vector3(0, 1.5, 0))
		global_position = screen_pos
		
func start():
	print("started")
	waiting=true

func stop():
	waiting=false
