extends CharacterBody3D

const SPEED = 5.0

@export var knight_model: Node3D
@export var knight_animation_player: AnimationPlayer
@export var knight_animation_tree: AnimationTree
@export var knight_run_animation: String
@export var knight_attack_animation: String

func _ready():
	knight_model = $KnightModel

func _physics_process(delta):
	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("Left", "Right", "Up", "Down")

	# Isometric direction mapping
	var isometric_dir = Vector3(input_dir.x + input_dir.y, 0, input_dir.y - input_dir.x).normalized()

	if isometric_dir.length() > 0:
		velocity.x = isometric_dir.x * SPEED
		velocity.z = isometric_dir.z * SPEED

		# Calculate the target rotation
		var target_rotation = Quaternion(Vector3.UP, atan2(isometric_dir.x, isometric_dir.z))

		# Smoothly interpolate the current rotation towards the target rotation
		var current_rotation = knight_model.global_transform.basis.get_rotation_quaternion()
		var new_rotation = current_rotation.slerp(target_rotation, delta * 10)

		# Apply the new rotation
		knight_model.global_transform.basis = Basis(new_rotation)

		if knight_animation_player:
			#knight_animation_player.set_speed_scale(2.0)
			#knight_animation_player.play(knight_run_animation)
			knight_animation_tree["parameters/Run/blend_amount"] = 1.0

	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		knight_animation_tree["parameters/Run/blend_amount"] = 0.0

	move_and_slide()

func _input(event):
	if event.is_action_pressed("Attack"):
		#knight_animation_player.set_speed_scale(1.0)
		#knight_animation_player.play(knight_attack_animation)
		knight_animation_tree["parameters/Attack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
