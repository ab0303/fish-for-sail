extends CharacterBody3D

enum State { SAILING, SAILING_AT_HELM, PORT_IDLE, PORT_CARRYING }
var state = State.SAILING

const SPEED = 6.0

@onready var player_interactor = $PlayerInteractor
@onready var port_interactor = $PortInteractor

func _ready() -> void:
	$blobguy_v2/AnimationPlayer.speed_scale = 2
	port_interactor.set_process_input(false)

func _physics_process(delta: float) -> void:
	if state == State.SAILING_AT_HELM:
		return
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var camera = get_viewport().get_camera_3d()
	var cam_basis = camera.global_transform.basis
	var forward = Vector3(cam_basis.z.x, 0, cam_basis.z.z).normalized()
	var right = Vector3(cam_basis.x.x, 0, cam_basis.x.z).normalized()
	var direction = (forward * input_dir.y + right * input_dir.x).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	if direction.length() > 0.1:
		global_rotation.y = atan2(direction.x, direction.z)
		$blobguy_v2/AnimationPlayer.play("Player_Walk")
	else:
		$blobguy_v2/AnimationPlayer.play("Player_idle")
	
	move_and_slide()

func set_state(new_state: State) -> void:
	state = new_state
	match state:
		State.SAILING, State.SAILING_AT_HELM:
			player_interactor.set_process_input(true)
			port_interactor.set_process_input(false)
		State.PORT_IDLE, State.PORT_CARRYING:
			player_interactor.set_process_input(false)
			port_interactor.set_process_input(true)
