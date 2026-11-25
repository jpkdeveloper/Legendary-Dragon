extends CharacterBody3D
class_name PlayerCharacter

const SPEED = 5.0

@export var knight_attack_animation: String = "1H_Attack_Horizontal"
@export var knight_attack_particle_prefab: PackedScene
@export var knight_material: Material
@export var knight_damage: int = 10
@export var knight_base_attack_speed: float = 0.5
@export var knight_attack_particle_speed: float = 20
@export var knight_base_dash_cooldown: float = 1.0
@export var knight_base_dash_velocity: float = 40.0
@export var knight_base_dash_time_secs: float = 0.12
@export var knight_invincibility_time: float = 2
@export var dash_knockback_amount: float = 12
@export var hit_color: Color
@export var flicker_duration: float

@onready var knight_model: Node3D = $KnightModel
@onready var knight_animation_player: AnimationPlayer = $KnightModel/playerCharacter_anim_player
@onready var knight_animation_tree: AnimationTree = $KnightModel/playerCharacter_anim_tree
@onready var dash_knockback_area: Area3D = $KnightModel/DashKnockbackCollider

var delta_time: float

var attack_cooldown_timer: float = 0
var dash_cooldown_timer: float = 0
var invincibility_timer: float = 0

var knockback = Vector3.ZERO
var _velocity = Vector3.ZERO
var mouse_dir = Vector3(0, 0, 1)
var dash_direction = Vector3(0, 0, 1)
var dash_time: float = 0
var movement_allowed: bool = true

var dashing = false
var dash_knockback_set = {}

var _knight_shader: StandardMaterial3D
var originalColor: Color
var _current_color: Color
var current_color: Color:
	get:
		return _current_color
	set(value):
		_knight_shader.albedo_color = value
		_current_color = value

var isFlickering: bool = false
var immune: bool = false
var knight_max_health: int = 5
var knight_current_health: int = 5

func take_damage():
	if(invincibility_timer > 0 || immune):
		return
	knight_current_health -= 1
	var level = GameManager.get_level_region() as LevelRegion
	var healthRef = level.PlayerHealthRef as PlayerHealth
	healthRef.change_health(knight_current_health)
	SoundManager.PlayerHurt.playing = true
	invincibility_timer = knight_invincibility_time

	if(knight_current_health <= 0):
		_die()

	_flicker()

func _die():
	if(immune):
		return
	var level = GameManager.get_level_region() as LevelRegion
	var retryRef = level.RetryRef as RetryTransition
	retryRef.retry()

func set_knockback(direction: Vector3, magnitude: float):
	knockback = direction.normalized() * magnitude

func set_movement_allowed(allowed: bool):
	movement_allowed = allowed

func _ready():
	var animation = knight_animation_player.get_animation(knight_attack_animation)
	var original_duration = animation.length
	var speed_factor = original_duration / knight_base_attack_speed
	knight_animation_tree["parameters/AttackScale1/scale"] = speed_factor;
	knight_animation_tree["parameters/AttackScale2/scale"] = speed_factor;
	knight_animation_tree["parameters/ChargeScale/scale"] = 2.5
	_knight_shader = knight_material as StandardMaterial3D
	originalColor = _knight_shader.albedo_color
	current_color = originalColor
	_face_dragon.call_deferred()


# Spawn facing the dragon.
func _face_dragon():
	var level = GameManager.get_level_region() as LevelRegion
	if level == null or level.DragonRef == null:
		return
	var to_dragon = level.DragonRef.global_position - global_position
	to_dragon.y = 0
	if to_dragon.length() > 0.01:
		_rotate_to_face_dir(to_dragon)

func _get_mouse_pos_3d(ray_length=1000):
	var mouse_pos = get_viewport().get_mouse_position()
	var levelRegion = GameManager.get_level_region()
	var from = levelRegion.Camera.project_ray_origin(mouse_pos)
	var to = from + levelRegion.Camera.project_ray_normal(mouse_pos) * ray_length
	return Plane(Vector3.UP, 0).intersects_ray(from, to)

func _rotate_to_face_dir(direction):
	var lookdir = atan2(direction.x, direction.z)
	knight_model.rotation.y = lookdir

func _dash():
	move_and_slide()
	_rotate_to_face_dir(dash_direction)
	for collider in dash_knockback_area.get_overlapping_bodies():
		if collider is RigidBody3D:
			var rigidbody = collider as RigidBody3D
			# Only knockback each enemy once
			if not dash_knockback_set.has(rigidbody.get_instance_id()):
				var push_dir = rigidbody.global_position - global_position
				rigidbody.apply_impulse(push_dir * dash_knockback_amount)
				dash_knockback_set[rigidbody.get_instance_id()] = true
				var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
				if collisionLayerName == "Enemy":
					collider.take_damage(2)
					SoundManager.Hit1.playing = true


func _physics_process(delta):
	delta_time = delta
	attack_cooldown_timer -= delta
	dash_cooldown_timer -= delta
	invincibility_timer -= delta

	var time = Time.get_unix_time_from_system()

	var mouse_pos_3d = _get_mouse_pos_3d()
	if mouse_pos_3d:
		mouse_pos_3d.y = global_position.y
		mouse_dir = (mouse_pos_3d - global_position).normalized()

	if movement_allowed:
		if dashing:
			if time >= dash_time + knight_base_dash_time_secs || velocity.length() < SPEED:
				dashing = false
				velocity = Vector3(0,0,0)
				return
			else:
				_dash()
				return
		elif Input.is_action_pressed("Dash") && dash_cooldown_timer <= 0:
			dashing = true
			dash_time = time
			dash_direction = mouse_dir
			dash_cooldown_timer = knight_base_dash_cooldown
			knight_animation_tree["parameters/ChargeAttack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
			SoundManager.Charge.playing = true
			velocity = mouse_dir * knight_base_dash_velocity
			dash_knockback_set.clear()
			_dash()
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
	if(dashing):
		return
	if Input.is_action_pressed("Attack") && attack_cooldown_timer <= 0:
		SoundManager.PlayerAttack.playing = true
		knight_animation_tree["parameters/RunAttack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		knight_animation_tree["parameters/IdleAttack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		attack_cooldown_timer = knight_base_attack_speed;
		#@onready var attackHitBox: Area3D = $AttackHitBox
		#@onready var attackHitBoxCollider: CollisionPolygon3D = $AttackHitBox/Collider
		var attack_particle = knight_attack_particle_prefab.instantiate()
		get_tree().root.get_child(0).add_child(attack_particle)
		attack_particle.global_transform = global_transform
		attack_particle.look_at(attack_particle.global_position - mouse_dir, Vector3.UP)
		var forward = -attack_particle.global_transform.basis.z.normalized()
		attack_particle.global_position -= forward * 1.5

		attack_particle.change_velocity(mouse_dir, knight_attack_particle_speed)

func _flicker():
	if(isFlickering):
		return
	isFlickering = true

	var flicker_hit = true;
	while(invincibility_timer * 0.90 > 0 || flicker_hit == false):
		if(flicker_hit):
			var tween = create_tween()
			tween.set_trans(Tween.TRANS_LINEAR)
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(self, "current_color", hit_color, flicker_duration)
			await tween.finished
			flicker_hit = false
		else:
			var tween = create_tween()
			tween.set_trans(Tween.TRANS_LINEAR)
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(self, "current_color", originalColor, flicker_duration)
			await tween.finished
			flicker_hit = true
	isFlickering = false
