extends CharacterBody3D

const SPEED = 5.0

@export var knight_attack_animation: String = "1H_Attack_Horizontal"
@export var knight_base_attack_speed: float = 0.75
@export var knight_base_dash_cooldown: float = 2.0
@export var knight_base_dash_velocity: float = 50.0
@export var knight_base_attack_knockback: float = 5.0

@onready var knight_model: Node3D = $KnightModel
@onready var knight_animation_player: AnimationPlayer = $KnightModel/playerCharacter_anim_player
@onready var knight_animation_tree: AnimationTree = $KnightModel/playerCharacter_anim_tree
@onready var attackHitBox: Area3D = $AttackHitBox

var attack_cooldown_timer: float = 0
var dash_cooldown_timer: float = 0
var knockback = Vector3.ZERO
var _velocity = Vector3.ZERO

var dashing = true

func set_knockback(direction: Vector3, magnitude: float):
	knockback = direction.normalized() * magnitude

func _ready():
	var animation = knight_animation_player.get_animation(knight_attack_animation)
	var original_duration = animation.length
	var speed_factor = original_duration / knight_base_attack_speed
	knight_animation_tree["parameters/AttackScale1/scale"] = speed_factor;
	knight_animation_tree["parameters/AttackScale2/scale"] = speed_factor;

func _physics_process(delta):
	if Input.is_action_pressed("Dash") && dash_cooldown_timer <= 0:
		dash_cooldown_timer = knight_base_dash_cooldown
		# TODO: Dash animation
		_velocity = get_global_transform().basis.x * knight_base_dash_velocity
		move_and_slide()
		dashing = true
		await get_tree().create_timer(knight_base_dash_cooldown).timeout
		dashing = false
		return

	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("Left", "Right", "Up", "Down")

	# Isometric direction mapping
	var isometric_dir = Vector3(input_dir.x + input_dir.y, 0, input_dir.y - input_dir.x).normalized()

	if isometric_dir.length() > 0:
		_velocity.x = isometric_dir.x * SPEED
		_velocity.z = isometric_dir.z * SPEED

		# Calculate the target rotation
		var target_rotation = Quaternion(Vector3.UP, atan2(isometric_dir.x, isometric_dir.z))

		# Smoothly interpolate the current rotation towards the target rotation
		var current_rotation = knight_model.global_transform.basis.get_rotation_quaternion()
		var new_rotation = current_rotation.slerp(target_rotation, delta * 10)

		# Apply the new rotation
		knight_model.global_transform.basis = Basis(new_rotation)

		if knight_animation_player:
			knight_animation_player.set_speed_scale(2.0)
			#knight_animation_player.play(knight_run_animation)
			#knight_animation_tree["parameters/Run/blend_amount"] = 1.0
			knight_animation_tree.set("parameters/Transition/transition_request", "RunState")

	else:
		_velocity.x = move_toward(_velocity.x, 0, SPEED)
		_velocity.z = move_toward(_velocity.z, 0, SPEED)
		#knight_animation_tree["parameters/Run/blend_amount"] = 0.0
		knight_animation_tree.set("parameters/Transition/transition_request", "IdleState")

	velocity = _velocity
	# Apply knockback vector
	if knockback:
		# Hardcoding the direction here because I don't want to do the math
		if velocity.z < 0:
			velocity.z = 0
		velocity += knockback

	move_and_slide()

	attack_cooldown_timer -= delta
	dash_cooldown_timer -= delta
	if Input.is_action_pressed("Attack") && attack_cooldown_timer <= 0:
		knight_animation_tree["parameters/RunAttack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		knight_animation_tree["parameters/IdleAttack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		attack_cooldown_timer = knight_base_attack_speed;
		#@onready var attackHitBox: Area3D = $AttackHitBox
		#@onready var attackHitBoxCollider: CollisionPolygon3D = $AttackHitBox/Collider
		for node in attackHitBox.get_overlapping_bodies():
			if node is RigidBody3D:
				var rigidbody = node as RigidBody3D
				var direction = rigidbody.global_position - global_position
				rigidbody.apply_impulse(direction * knight_base_attack_knockback)
				print("Attacked %s" % rigidbody.name)

