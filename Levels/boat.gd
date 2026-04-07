extends CharacterBody3D

@export var progres: ProgressBar
@export var port: Node3D
@export var FORWARD_SPEED = 2.0
const TURN_SPEED = 1.2
const ANGULAR_DAMPING = 3.0
const DRIFT_FACTOR = 0.9
const SPEED_LOSS_ON_TURN = 0.1
const RETURN_SPEED = 0.3

var start_distance_to_port: float = 0.0
var angular_vel: float = 0.0
var base_rotation: float = 0.0
var at_helm: bool = false

func _ready() -> void:
	base_rotation = rotation.y
	start_distance_to_port = global_position.distance_to(port.global_position)+20

func _physics_process(delta: float) -> void:
	var distance_to_port = global_position.distance_to(port.global_position)
	progres.value = (1-distance_to_port/start_distance_to_port)*100
	# Strip any velocity pushed onto us by child collisions
	var forward = -global_transform.basis.z
	var forward_speed = velocity.dot(forward)
	velocity = forward * clamp(forward_speed, 0.0, FORWARD_SPEED)

	# --- Steering input ---
	var turn_input = 0.0
	if at_helm:
		if Input.is_action_pressed("ui_left"):
			turn_input = -1.0
		elif Input.is_action_pressed("ui_right"):
			turn_input = 1.0

	if turn_input != 0.0:
		angular_vel += turn_input * TURN_SPEED * delta
		angular_vel = lerp(angular_vel, 0.0, ANGULAR_DAMPING * delta)
	else:
		angular_vel = lerp(angular_vel, 0.0, ANGULAR_DAMPING * delta)
		rotation.y = lerp(rotation.y, base_rotation, RETURN_SPEED * delta)

	# Apply rotation with 45-degree clamp
	rotation.y += angular_vel * delta
	rotation.y = clamp(rotation.y, base_rotation - PI / 4.0, base_rotation + PI / 4.0)

	# Kill momentum at limits
	if rotation.y >= base_rotation + PI / 4.0 and angular_vel > 0.0:
		angular_vel = 0.0
	elif rotation.y <= base_rotation - PI / 4.0 and angular_vel < 0.0:
		angular_vel = 0.0

	var turn_penalty = 1.0 - abs(angular_vel) * SPEED_LOSS_ON_TURN
	turn_penalty = clamp(turn_penalty, 0.5, 1.0)
	var target_speed = FORWARD_SPEED * turn_penalty
	var target_vel = forward * target_speed
	velocity.x = lerp(target_vel.x, velocity.x, DRIFT_FACTOR * delta * 3.0)
	velocity.z = lerp(target_vel.z, velocity.z, DRIFT_FACTOR * delta * 3.0)
	velocity.x = lerp(velocity.x, target_vel.x, (1.0 - DRIFT_FACTOR) * delta * 6.0)
	velocity.z = lerp(velocity.z, target_vel.z, (1.0 - DRIFT_FACTOR) * delta * 6.0)
	move_and_slide()
